# ADR 0003: GNOME and KDE both first-class; Flatpak in v1

Date: 2026-12-13. Status: accepted (owner, Gates 3 and 4). The desktops part is replaced by ADR 0009.

**Desktops:** every release is tested on GNOME and on KDE Plasma, under both Wayland and
X11 (`docs/MANUAL-TEST.md`). A KDE regression blocks a release, just like a GNOME one.

**Flatpak:** shipped in v1 alongside native packages. It needs the `ptyxis-agent`
host-helper approach to reach host PTYs and Podman/Toolbox/Distrobox, so the manifest's
permissions have to be documented and justified one by one (§9 of the handoff). The GPU
strip inside the Flatpak can't see the host's NVML unless the driver extension is present,
so it must hide cleanly there.
