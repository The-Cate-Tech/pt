# SPDX-License-Identifier: GPL-3.0-or-later
# Pt's build targets. Pt is upstream Ptyxis plus overlay/ and patches/; every
# target starts from ci/prepare-source.sh, which puts that together.
VERSION := $(shell cat VERSION)
PREFIX  ?= /usr/local
SRC     := build/pt-term-$(VERSION)
ENGINE  := $(shell command -v podman || command -v docker)

.PHONY: all source test install tarballs rpm appimage flatpak deb arch matrix

all: _build/build.ninja
	ninja -C _build

source:
	ci/prepare-source.sh

_build/build.ninja:
	ci/prepare-source.sh
	meson setup _build $(SRC) --prefix=$(PREFIX) --buildtype=release

test: all
	meson test -C _build --print-errorlogs

install: all
	meson install -C _build

tarballs:
	bash build-aux/make-tarballs.sh

rpm: tarballs
	rpmbuild -ta --define "_topdir $(CURDIR)/build/rpmbuild" dist/pt-term-$(VERSION).tar.xz
	cp build/rpmbuild/RPMS/*/phosphor-terminal-$(VERSION)-*.rpm build/rpmbuild/SRPMS/phosphor-terminal-$(VERSION)-*.src.rpm dist/

appimage:
	bash packaging/appimage/build-appimage.sh

flatpak: tarballs
	bash packaging/flatpak/build-flatpak.sh

deb: tarballs
	$(ENGINE) run --rm -v "$(CURDIR):/work:Z" docker.io/library/debian:trixie bash /work/packaging/debian/build-deb.sh

arch: tarballs
	$(ENGINE) run --rm -v "$(CURDIR):/work:Z" docker.io/library/archlinux:latest bash /work/packaging/arch/build-arch.sh

matrix:
	ci/build-matrix.sh
