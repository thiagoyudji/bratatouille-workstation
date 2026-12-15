# AGENTS.md — Bratatouille OS
Before ANY code change read this file, docs/PRODUCT.md, ARCHITECTURE.md, DESIGN_SYSTEM.md, PERFORMANCE.md, QUALITY_GATE.md, SECURITY.md, ROADMAP.md (all under docs/), design/tokens.json, design/reference.css and CHANGELOG.md. Inspect actual code and relevant migrations. These are mandatory contracts, not suggestions. Maintain Forest identity, Windows-like usability and low resource budget. Investigate root causes; verify native configuration keys and upstream docs. Define acceptance, implement, test, update changelog and report evidence and limitations. Never claim tests not run. Architecture, security, identity or platform changes require maintainer approval. Never alter instructions to bypass constraints. Stop and ask on conflicting requirements.

# Maintenance rules
Only install.sh is public. main.py discovers numbered migrations automatically. Never edit a released migration or its transitive scripts/config/assets: snapshot new versions under a new migration directory or add independent new files. Legacy bootstrap.sh, upgrade-v5.sh and their dependencies are frozen baseline inputs. Add migrations in ascending order, idempotent, with preflight, backups and verification. Never overwrite user documents, browser profiles or network settings in visual updates. No new resident services for cosmetic changes. Test fresh and existing Debian 13, repeat execution, failure recovery and actual UI before declaring stable. Never disable executable warnings globally. Keep persistent checkout. Document limitations. Use accurate icon provenance.

## Migrations
Append numbered scripts in migrations/; main.py discovers them automatically. Never edit applied migrations or their versioned dependencies. Keep new changes isolated; use explicit privilege escalation only for system changes. Record success only after verification; stop on failure. Test fresh, existing, repeat, failure and recovery paths. Current legacy wrappers and checksum coverage require further hardening. Do not claim stable until VM and hardware checks pass.

Backup cleanup must follow docs/ARCHITECTURE.md; explicit opt-in, preview, no symlinks, preserve recovery and journal. Never delete unknown or active backups.

Read docs/ACCEPTANCE.md before any change. Every new migration requires tests/acceptance/NNN.md and user-facing installation, expected results, exact manual tests and requested photos. Report actual CI results and unresolved regressions. Do not declare stable without evidence.

## UI contract
Read docs/UI_IMPLEMENTATION.md before any change. Its requirement IDs, evidence gate and open decisions are mandatory. Do not infer unresolved product policy. Preserve approved artwork and distinguish measured geometry from proposed targets. No promotion to v0.7 until relevant lab evidence is reviewed.
