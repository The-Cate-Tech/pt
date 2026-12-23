# ADR 0007: Bring upstream's bug fixes back, keep the base at 47.13

Date: 2026-12-23. Status: accepted.

Pt stays on Ptyxis 47.13, because newer versions need newer libraries than Rocky 10 has
(ADR 0001). That leaves out two years of bug fixes, so the changes from 48 to 50.1 were
gone through, and the fixes that apply to 47.13 without new libraries are patch 0008.
Features were left out.

Bugs that newer Ptyxis versions still have, or that only matter to Pt, are patches 0009
and 0010. The generally useful ones (folder names, the systemd check) should be offered to
Ptyxis, as DIFFERENCES.md promises. **Not done yet.**
