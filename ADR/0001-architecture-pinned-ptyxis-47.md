# ADR 0001: Option A, a patch set on one pinned base, Ptyxis 47.13

Date: 2026-12-13. Status: accepted (owner, Gate A).

**Context:** Phase 0 built unmodified upstream source. 47.13 builds and passes its tests on
Rocky 10, Debian 13, Fedora 45 and Arch. 50.1 needs libadwaita ≥ 1.8 and VTE ≥ 0.79, so it
fails on Rocky 10 (1.6 / 0.78) and Debian 13 (1.7.6).

**Decision:** Pt is a versioned patch series plus new files on top of **Ptyxis 47.13**,
built from that same tree on every target. It doesn't track each distro's Ptyxis line.

**Consequences:** there's one patch series to maintain. Fedora and Arch users run an older
base than their distro's Ptyxis. Pt depends on fixes landing in the 47 branch, mostly Red
Hat backports, or does its own backports. Rebase only when Rocky's floor can build a newer
line.
