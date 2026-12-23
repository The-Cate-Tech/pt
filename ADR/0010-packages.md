# ADR 0010: Packages

Date: 2026-12-23. Status: accepted.

**One source.** `build-aux/make-tarballs.sh` puts Ptyxis, overlay and patches together in
`pt-term-<version>.tar.xz`. RPM, Flatpak, .deb and Arch package are all built from that file,
with no network. Two runs give the same checksum.

**Who builds.** Release files are built on the maintainer's Rocky 10 machine, tested, and
attached to a draft. GitHub only makes the empty draft (`release.yml`) and checks the code
(`ci.yml`, `security-scan.yml`). This replaces the workflow that built the AppImage on GitHub.

**Flatpak permissions, one by one.**

| Permission | Why |
|---|---|
| wayland, fallback-x11, ipc | show the window |
| dri | draw with the GPU, and reach its status (not tested in the Flatpak with a real card) |
| talk to `org.freedesktop.Flatpak` | start your shell on your system. This one permission makes the sandbox weak, and a terminal is useless without it |

Left out, though Ptyxis's own manifest has them: network, access to all files, and
`allow=devel`. Shells run outside the sandbox and have everything they need.
