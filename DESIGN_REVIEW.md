# AdPilot — Design & UX review

_Using the vendored `frontend-design`, `theme-factory`, `brand-guidelines` and
`webapp-testing` skills. Method: rendered the studio at desktop (1280) and mobile
(390), reviewed against the frontend-design methodology (distinctiveness, typography,
visual structure, motion, accessibility floor, copy)._

## Fixed in this pass (studio.html, 120 tests still green)

1. **Accent coherence.** The UI used generic SaaS **indigo** (`--accent #6366F1`) for
   buttons/tabs/links, an unrelated **blue→cyan** logo gradient, and a **teal→clay**
   brand chip — three identities. Unified everything on the brand's own
   **teal `#0E7490` + clay `#C2905A`** (the colour already in the brand dot). Buttons,
   tabs, chips, links and the logo now read as one product. (One token + two gradients
   — easy to retune.)
2. **De‑uppercased labels.** Field/stat/section labels were tracked‑out ALL‑CAPS
   ("OBJECTIVE", "VARIANTS (ANGLES)", …) — the single commonest "AI‑generated" tell.
   Now sentence case.
3. **Accessibility floor.** Added `prefers-reduced-motion` (the result‑card shimmer and
   all transitions now stop for people who ask) and a visible `:focus-visible` ring on
   every interactive control (keyboard navigation was invisible before).

## Recommended — design/UX decisions I did not make unilaterally

1. **Distinctiveness.** The layout is still the "SaaS‑card kit": identical white rounded
   cards, one border‑radius and the same soft shadow on everything, a sparkle ✨ on the
   primary button. For a product that sells *non‑templated* creative, the tool's own UI
   should have a point of view — spend boldness in one place (a distinctive hero / brand
   workspace header), and vary card hierarchy so the critical panel (API keys) doesn't
   look like the minor one.
2. **Redundant primary action.** Two "Generate" buttons show at once (top bar +
   controls). Keep one.
3. **Empty states.** With no brand selected the studio shows "—" placeholders and an
   inert control panel; make it an invitation ("Add a brand to start"), and use the
   existing `.skeleton` instead of bare "Loading…".
4. **Native selects.** Objective / variants / engine dropdowns are unstyled browser
   `<select>`s — style them to match the custom inputs.
5. **Typography.** Inter everywhere is a safe default; a distinctive display face for
   headings would give the product its own voice (the `theme-factory` skill helps).

## Positives
Copy is strong — plain language, active voice, explains what each thing does ("Who can
use this AdPilot…"), which matches the frontend‑design writing guidance. The dark‑rail +
light‑content layout is clean and professional, and the EN/RO/EL/FR/DE switcher is present.

## Broader "review the entire" (beyond design)

- **Security:** comprehensive across the prior passes plus the external methodology; the
  one new finding (path traversal via slug) is fixed. No open *code‑level* vulns — the
  remaining items are operator actions (set `ADPILOT_BACKEND_KEY`) and the R2 image
  gallery. See `SECURITY_AUDIT.md`.
- **Code quality / architecture:** `studio.html` (~950 lines) and `api/app.py` (~1300
  lines) are monoliths — acceptable at this stage, but the planned frontend should be
  componentised (React/Next, per the plan) built with the vendored `frontend-design` /
  `theme-factory` skills rather than extending the single HTML file.
- **Tests:** 120 passing; studio JS passes `node --check`.
