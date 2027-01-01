# Phosphor Terminal (Pt)

**The reliability and security of Ptyxis, plus features that fill a real gap.**
Every Pt feature must name the gap it fills. If it can't, it goes to `docs/IDEAS.md`,
not into the code.

Pt is a container-aware terminal for Linux with the Phosphor look. It is based on
[Ptyxis](https://gitlab.gnome.org/chergert/ptyxis) by Christian Hergert, and it runs on
Rocky/RHEL 10, Fedora, Arch and Debian 13.

- **No network activity of its own.** No telemetry, no update checks, no downloads.
- **Installs next to Ptyxis.** The binary is `pt-term`, the app ID is
  `io.github.the_cate_tech.Pt`, and its settings are kept separately.
- **Phosphor palettes built in:** CRT, Modern (the default) and Synthwave. All three meet
  WCAG AA contrast.

**How Pt differs from Ptyxis:** see [docs/DIFFERENCES.md](docs/DIFFERENCES.md), the
honest list of what's different today, what's planned, and what stays the same on purpose.

Status: 0.2.2. GNOME is the desktop Pt is made for; KDE Plasma works but gets less testing.

By **Dennis Godowsky, a.k.a. Cate-Tech**.

## What Pt adds

- **Rename Tab.** Double-click a tab, press Ctrl+Shift+R, or right-click. The name stays when
  programs change the title and comes back after closing Pt. "Clear Tab Name" in
  the same menu brings the automatic one back. The shortcut can be changed in Preferences, Shortcuts.

The rest is in Preferences, Behavior, in the group "Pt".

- **Ask Before Pasting** (on). Text with several lines, a line ending, control characters
  or hidden characters is shown first, so nothing runs before you have read it. One plain
  line pastes at once.
- **Hide Secrets** (off; also one click in the status bar). Covers passwords, private keys
  and tokens that Pt recognises, and leaves them out when you copy. Made for screen
  sharing and recording.
- **GPU in Status Bar** (off). Load, memory, temperature and power, for NVIDIA and AMD.
- **Status Bar** (on). Pt's name, version and author, in small type below the terminal.

![Pt with Hide Secrets on: a password, a token and the password in a web address are covered](docs/screenshots/0.2.0-hide-secrets.png)

![Pt asking before it pastes three lines with an invisible character in them](docs/screenshots/0.2.0-ask-before-pasting.png)

What to know about Hide Secrets: it works from patterns, so it can miss some, and it does
not change the text in the terminal. Programs still see it, and so does pasting with the
middle mouse button. Your own patterns can be added:

```
gsettings set io.github.the_cate_tech.Pt secret-patterns "['ACME-[0-9]{6,}']"
```

## Install

Files are on [Releases](https://github.com/The-Cate-Tech/pt/releases). Check what you
downloaded first:

```
sha256sum -c --ignore-missing SHA256SUMS
```

Use one of these, not several at once: they share the same app ID.

**Rocky, Alma, RHEL 10 and Fedora**, with updates, from the
[Phosphor package repository](https://the-cate-tech.github.io/phosphor-packages):

```
sudo dnf install https://the-cate-tech.github.io/phosphor-packages/phosphor-repo.rpm
sudo dnf install phosphor-terminal
```

The package was called `pt-term` until 0.2.0. `sudo dnf upgrade` replaces it by itself.
The command is still `pt-term`.

If you once built Pt into your home folder (`~/.local`), remove that copy first. Its old
settings file would be used in place of the new one, and Pt would not start:

```
ninja -C _build uninstall
glib-compile-schemas ~/.local/share/glib-2.0/schemas
```

**Flatpak**, any distro:

```
flatpak install --user ./pt-0.2.2.flatpak
```

A terminal has to start programs on your system, so this Flatpak asks for the permission
to do that. It is for easy installing, not for isolation. Pt inside it gets no network and
no direct access to your files.

**Debian 13 and Arch:** recipes are in `packaging/`. `make deb` and `make arch` build a
package in a container.

## The AppImage

`Pt-0.2.2-x86_64.AppImage` runs on any x86_64 distro
with glibc 2.39 or newer: Rocky/RHEL 10, Fedora, Arch, Debian 13, Ubuntu 24.04 and later.
It uses your system's graphics drivers, display libraries and fonts, which any graphical
desktop has, and bundles everything else.

```
chmod +x Pt-*-x86_64.AppImage
./Pt-*-x86_64.AppImage
```

The first line makes it executable and the second runs it.

**For Pt's icon in your app grid and dock**, integrate the AppImage. The easy way is
[Gear Lever](https://flathub.org/apps/it.mijorus.gearlever) (on Flathub), which handles it
and updates. Without it, these commands do the same by hand:

```
mkdir -p ~/Applications ~/.local/share/applications ~/.local/share/icons
mv Pt-*-x86_64.AppImage ~/Applications/Pt.AppImage
cd /tmp && ~/Applications/Pt.AppImage --appimage-extract 'usr/share/icons/*' >/dev/null
cp -r /tmp/squashfs-root/usr/share/icons/hicolor ~/.local/share/icons/ && rm -rf /tmp/squashfs-root
cat > ~/.local/share/applications/io.github.the_cate_tech.Pt.desktop <<EOF
[Desktop Entry]
Name=Phosphor Terminal
Comment=A container-oriented terminal with the Phosphor look
Exec=$HOME/Applications/Pt.AppImage
Icon=io.github.the_cate_tech.Pt
Type=Application
Categories=System;TerminalEmulator;
StartupNotify=true
EOF
```

Those steps move the AppImage to `~/Applications/Pt.AppImage`, copy its icons into your
icon folder, and create a menu entry. GNOME and KDE match the running window to that
entry by Pt's app ID, so the dock shows the real icon. Without integration, GNOME on
Wayland shows a generic icon for a running AppImage.

Use either the AppImage or a native install of Pt, not both. They share the app ID, so two
menu entries would collide. Shells started from the AppImage see your normal system
environment; nothing from the bundle leaks into them (ADR 0006).

## Build

On Rocky/RHEL 10 or Fedora, this installs what the build needs (it asks first), then
builds, tests and installs Pt:

```
build-aux/setup-build-deps.sh
make test PREFIX=/usr
sudo make install PREFIX=/usr
```

Packages are built with `make tarballs`, `make rpm`, `make appimage` and `make flatpak`.
The files land in `dist/`.

After the first install, reload the session bus, or log out and in. Until then, the app
icon won't launch Pt; typing `pt-term` still works. Pt is D-Bus activated, and the bus
only reads new service files when it starts or reloads:

```
busctl --user call org.freedesktop.DBus /org/freedesktop/DBus org.freedesktop.DBus ReloadConfig
```

Check every target distro in containers (needs podman):

```
ci/build-matrix.sh
```

## How the source is put together

Pt is a patch series on a pinned upstream release, not a copy of the whole codebase.
`ci/prepare-source.sh` downloads Ptyxis 47.13, checks its SHA-256, adds `overlay/` (new
files) and applies `patches/` in order. See `ADR/` for why, and `LEARNING.md` for a
plain-language walkthrough.

## License

GPL-3.0-or-later, inherited from Ptyxis. Upstream copyright notices are kept.
Full text in [LICENSE](LICENSE); what's covered and how in [LICENSING.md](LICENSING.md);
name and icon rules in [TRADEMARKS.md](TRADEMARKS.md). History: [CHANGELOG.md](CHANGELOG.md).
Test plan: [TESTING.md](TESTING.md).

## AI assistance

Pt is built with help from Claude (Anthropic). Commits carry an `Assisted-by:` trailer.
Every decision is recorded in `ADR/` and reviewed by the maintainer, Dennis Godowsky.

The policy for the whole suite: [AI-POLICY.md](AI-POLICY.md).
