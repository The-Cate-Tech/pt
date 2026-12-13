# ADR 0002: v1 differentiators

Date: 2026-12-13. Status: accepted (owner, Gate 5).

**In v1:** 7.1 GPU strip, 7.2 secret masking, 7.4 local-only helper (separate process,
off by default, no cloud endpoints, never auto-runs).

**Out of v1:** 7.3 command blocks. Phase 0 found that a version without collapse is
feasible on all targets (VTE termprop signals plus a `vte.ext.pt.status` property).
Collapsing would need a VTE patch. The idea is parked in `docs/IDEAS.md`.

**Order:** 7.1, then 7.2, then 7.4, each behind a flag and each hiding cleanly when its
dependency is missing.
