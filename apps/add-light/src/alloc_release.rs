//! Give memory the system allocator keeps after frees back to the system
//! ([`add_light_engine::memory::set_release_hook`]). The platform call lives in
//! `add-light-sysmem`, the workspace's only crate allowed `unsafe`.

/// Install the hook.
pub fn install() {
    add_light_engine::memory::set_release_hook(release);
}

fn release() {
    let _ = add_light_sysmem::release_free_memory();
}
