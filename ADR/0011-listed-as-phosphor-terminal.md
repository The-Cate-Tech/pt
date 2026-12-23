# ADR 0011: Listed as Phosphor Terminal

Date: 2026-12-23. Status: accepted (owner). Changes the package and display name of ADR 0004.

"Pt" and `pt-term` disappear among hundreds of results. The owner wants every app he builds
to be found by searching for "phosphor", with its sister apps next to it.

| | Before | Now |
|---|---|---|
| Name in stores, app grid, About | Pt | Phosphor Terminal |
| Package (RPM, .deb, Arch) | `pt-term` | `phosphor-terminal`, replaces `pt-term` |
| Command | `pt-term` | the same: Phosphor Files, Convert and people's scripts use it |
| App ID, settings | `io.github.the_cate_tech.Pt` | the same: a new ID would lose settings and pins |
| In the window, status bar, icon | Pt | the same |
| Repository, source tarball | `pt`, `pt-term-VERSION.tar.xz` | the same |
