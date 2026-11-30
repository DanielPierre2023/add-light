#!/usr/bin/env bash
# App-specific installer and package assertions retained alongside shared packaging lint.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

for want in '<UIRef Id="AddLightUI" />' 'Value="InstallDirDlg"' '<Property Id="WIXUI_INSTALLDIR" Value="INSTALLFOLDER" />' \
    'Key="Software\ADD Light" Name="InstallFolder"' 'Value="LaunchADD Light"'; do
  grep -qF "$want" packaging/windows/add-light.wxs || { echo "::error::add-light.wxs lost: $want" >&2; exit 1; }
done
grep -qF '<DialogRef Id="ExitDialog" />' packaging/windows/add-light.wxs \
  || { echo "::error::ExitDialog is not referenced; installs and removes end without a completion dialog" >&2; exit 1; }

python3 - <<'PYEOF'
import yaml
manifests = []
for name in ("com.addindividualsolutions.add-light.yml", "com.addindividualsolutions.add-light.bundle.yml"):
    with open("packaging/linux/flatpak/" + name) as source:
        manifest = yaml.safe_load(source)
    assert manifest["id"] == "com.addindividualsolutions.add-light" and manifest["command"] == "add-light", name
    # Without this talk-name the sandbox hides the accessibility bus and Orca cannot see the app.
    assert "--talk-name=org.a11y.Bus" in manifest["finish-args"], f"{name} lost --talk-name=org.a11y.Bus"
    # Without the host's cursor themes the pointer vanishes on Wayland once a tool hides it (#1657).
    xcursor = [a for a in manifest["finish-args"] if a.startswith("--env=XCURSOR_PATH=")]
    assert xcursor == ["--env=XCURSOR_PATH=~/.icons:/run/host/user-share/icons:/run/host/share/icons:/app/share/icons:/usr/share/icons:/usr/share/runtime/share/icons:~/.cursors"], f"{name}: XCURSOR_PATH is {xcursor}"
    manifests.append(manifest)
for key in ("runtime", "runtime-version", "sdk", "finish-args"):
    assert manifests[0][key] == manifests[1][key], f"Flatpak manifests disagree on {key}"
print("ADD Light package identity ok")
PYEOF

# The macOS bundle must declare only file types ADD Light can open. It used to carry PhotoCraft's
# `.pcraft` document type and imported PSB/QOI declarations, so Launch Services typed PhotoCraft
# documents as ADD Light's and `.pcraft` had three claimant apps (issue #1951). plistlib parses the
# template as a property list too, which is the syntax check package.sh's `plutil -lint` repeats on
# the substituted file.
python3 - <<'PYEOF'
import plistlib
with open("packaging/macos/Info.plist.in", "rb") as source:
    plist = plistlib.load(source)
for key, value in {
    "CFBundleIdentifier": "com.addindividualsolutions.add-light",
    "CFBundleExecutable": "ADD Light",
    "CFBundleIconFile": "ADD Light",
    "LSMinimumSystemVersion": "11.0",
}.items():
    assert plist.get(key) == value, f"Info.plist {key}: {plist.get(key)!r}, expected {value!r}"
for key in ("CFBundleShortVersionString", "CFBundleVersion", "AddLightVersion", "AddLightBuildCommit"):
    assert plist.get(key), f"Info.plist lost {key}"
declared = set()
for section in ("UTExportedTypeDeclarations", "UTImportedTypeDeclarations"):
    for entry in plist.get(section, []):
        tags = entry.get("UTTypeTagSpecification", {})
        declared.update(tags.get("public.filename-extension", []))
        declared.update(tags.get("public.mime-type", []))
        declared.add(entry.get("UTTypeIdentifier", ""))
unsupported = {name.lower() for name in declared} & {
    "pcraft",
    "psb",
    "qoi",
    "application/x-add-light",
    "com.addindividualsolutions.add-light.document",
    "com.addindividualsolutions.add-light.qoi",
    "com.adobe.photoshop-large-image",
}
assert not unsupported, f"Info.plist declares types ADD Light cannot open: {sorted(unsupported)}"
print("ADD Light macOS bundle types ok")
PYEOF
