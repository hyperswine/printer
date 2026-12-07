# Style and safety audit · 7 December 2026

Kind: catalogue only. No code was changed in the audit, and this pull request adds documentation only. It is the per-repo extract of a survey of the hyperswine fpr/Sol trees (ARI-53), measured against fprisc's own style docs.

Scanned from this repo's origin default branch at `a700ab0ccf12` (`a700ab0ccf1299696b08ddcbc09582c1bddb027f`), 6–7 December 2026, Australia/Sydney (AEDT, UTC+11).

## Summary

Printer is an extracted fprisc example (ORIGIN.md points at fprisc `8a25e670`; the README still says it was tested with Homebrew FP-RISC **0.12.0**). The scan produced **50** findings, and the most serious is a **build break**: the dashboard imports **25** std aliases that were removed in fprisc v0.17.0 (`std/sockettransport`, `std/resolver`, `std/connect`, `std/watchedtransport`, `std/osnet`, `std/osio`, `std/httpclient`, `std/ownedmqtt`, and others). None of those files exist in current fprisc `std/`, so this tree cannot build on 0.17 or 0.18 until the imports are rewritten.

Six files still have a blanket `unsafe base.` header. There is no toolchain lock (unlike qrepo's `fpr.toml`).

| severity | findings |
|---|---|
| high | 32 |
| med | 11 |
| low | 7 |
| **total** | **50** |

| category | high | med | low | total |
|---|---|---|---|---|
| `build-break` | 1 | 0 | 0 | 1 |
| `deprecated` | 25 | 0 | 0 | 25 |
| `stale-pin` | 1 | 0 | 0 | 1 |
| `unsafe-blanket` | 5 | 0 | 1 | 6 |
| `unsafe-sig` | 0 | 1 | 0 | 1 |
| `duplicate-helper` | 0 | 10 | 0 | 10 |
| `hal-names` | 0 | 0 | 6 | 6 |

Scanner totals for this repo (line or file counts, not finding rows):

| measure | count |
|---|---|
| `.fpr` files | 18 |
| `.sol` files | 5 |
| Explicit `: unsafe` signatures | 2 |
| `| effect` / `| coeffect` / `| pure` annotations | 1 |
| `measure` lines | 1 |
| Precondition lines | 6 |
| `|>` pipeline lines | 1 |
| `error` calls | 8 |
| Bare HAL name lines | 41 |
| Headerless `.fpr` files | 12 |

## Style basis

The ideal style is taken from fprisc's own docs and from its best-written modules (`core/prelude.fpr`'s blessed list schemes, `std/list.fpr`'s measured range schemes). These pages live in [hyperswine/fprisc](https://github.com/hyperswine/fprisc):

| Source | Rule |
|---|---|
| [`docs/archive/2026-09-02-DESIGN_PATTERNS.md`](https://github.com/hyperswine/fprisc/blob/main/docs/archive/2026-09-02-DESIGN_PATTERNS.md) §5 | Recursion schemes and `\|>` wherever possible. Explicit recursion is the exception and should be justifiable on the spot. Prefer builtin composition; do not spam helpers. |
| DESIGN_PATTERNS §2–§4, §6 | Data-last argument order so values pipe; one config record with `Module.defaults`; MVU, with effects as data returned from `update`; `Str.*` over bare HAL names (D1, proposed); one spelling per operation (D2). |
| [`docs/2026-11-29-STYLE-SWEEP.md`](https://github.com/hyperswine/fprisc/blob/main/docs/2026-11-29-STYLE-SWEEP.md) | Receive loops belong on `Sys.loop`; two-arm Bool `case` becomes `if`; drop blanket `unsafe module.` headers; replace prelude aliases with std. |
| [`docs/2026-09-19-PROFILES.md`](https://github.com/hyperswine/fprisc/blob/main/docs/2026-09-19-PROFILES.md) | `unsafe base.` is the blanket marker; `profile base, effects.` turns on effects and coeffects; a file with no header is Base. |
| [`docs/2026-11-29-PRECONDITIONS-SWEEP.md`](https://github.com/hyperswine/fprisc/blob/main/docs/2026-11-29-PRECONDITIONS-SWEEP.md) | Turn argument-validation `Err` into preconditions; replace `unsafe` structural walks with `measure`. |
| [`docs/2026-12-02-SURFACE-ERGONOMICS-IMPACT-ANALYSIS.md`](https://github.com/hyperswine/fprisc/blob/main/docs/2026-12-02-SURFACE-ERGONOMICS-IMPACT-ANALYSIS.md) | Prefer measured `List.foldRange` / `mapRange` / `buildRange` (and the planned `Int.foldRange` / `Int.times`) over hand loops. |
| [`docs/2026-11-25-STDLIB-DEPRECATIONS.md`](https://github.com/hyperswine/fprisc/blob/main/docs/2026-11-25-STDLIB-DEPRECATIONS.md), `compiler/Infer/Builtins.hs:86` | Deprecated std module aliases were removed in v0.17.0. `intMax` / `intMin` are refused in new commits (Int is arbitrary-precision in v1.0). |

## Findings

Findings are grouped by category, then by severity. A category with 40 or fewer rows is shown in full; larger ones give the count and the highest-severity examples. Every count below was taken from the audit tables; nothing was invented.

### `build-break` (1: 1 high)

Imports that no longer exist on fprisc ≥ 0.17, so the tree cannot build on the current toolchain.

Default suggested fix: Switch to the replacements in STDLIB-DEPRECATIONS (std/transport, std/tcp …)

| file:line | severity | what's wrong | suggested fix | effort |
|---|---|---|---|---|
| `src/printer-dashboard/cameraservice.fpr:5` | high | printer imports 25 removed std aliases (sockettransport, resolver, connect, watchedtransport, osnet, osio, httpclient, ownedmqtt …); none exist in fprisc std any more, so it cannot build on ≥0.17 | Switch to the replacements in STDLIB-DEPRECATIONS (std/transport, std/tcp …) | M |

### `deprecated` (25: 25 high)

Constructs `fpr commit` refuses, or std aliases removed in v0.17.0 (see fprisc `docs/2026-11-25-STDLIB-DEPRECATIONS.md`).

Default suggested fix: Import the replacement named in STDLIB-DEPRECATIONS

| file:line | severity | what's wrong | suggested fix | effort |
|---|---|---|---|---|
| `src/printer-dashboard/cameraservice.fpr:5` | high | imports deprecated `std/sockettransport` (alias removed in v0.17.0) | Import the replacement named in STDLIB-DEPRECATIONS | S |
| `src/printer-dashboard/cameraservice.fpr:8` | high | imports deprecated `std/resolver` (alias removed in v0.17.0) | Import the replacement named in STDLIB-DEPRECATIONS | S |
| `src/printer-dashboard/cameraservice.fpr:9` | high | imports deprecated `std/connect` (alias removed in v0.17.0) | Import the replacement named in STDLIB-DEPRECATIONS | S |
| `src/printer-dashboard/cameraservice.fpr:11` | high | imports deprecated `std/watchedtransport` (alias removed in v0.17.0) | Import the replacement named in STDLIB-DEPRECATIONS | S |
| `src/printer-dashboard/cameraservice.fpr:13` | high | imports deprecated `std/osnet` (alias removed in v0.17.0) | Import the replacement named in STDLIB-DEPRECATIONS | S |
| `src/printer-dashboard/cameraservice.fpr:14` | high | imports deprecated `std/osio` (alias removed in v0.17.0) | Import the replacement named in STDLIB-DEPRECATIONS | S |
| `src/printer-dashboard/cameraservice.fpr:16` | high | imports deprecated `std/httpcore` (alias removed in v0.17.0) | Import the replacement named in STDLIB-DEPRECATIONS | S |
| `src/printer-dashboard/cameraservice.fpr:17` | high | imports deprecated `std/httpclient` (alias removed in v0.17.0) | Import the replacement named in STDLIB-DEPRECATIONS | S |
| `src/printer-dashboard/gateway.fpr:7` | high | imports deprecated `std/sockettransport` (alias removed in v0.17.0) | Import the replacement named in STDLIB-DEPRECATIONS | S |
| `src/printer-dashboard/gateway.fpr:8` | high | imports deprecated `std/connect` (alias removed in v0.17.0) | Import the replacement named in STDLIB-DEPRECATIONS | S |
| `src/printer-dashboard/gateway.fpr:9` | high | imports deprecated `std/resolver` (alias removed in v0.17.0) | Import the replacement named in STDLIB-DEPRECATIONS | S |
| `src/printer-dashboard/gateway.fpr:10` | high | imports deprecated `std/httpcore` (alias removed in v0.17.0) | Import the replacement named in STDLIB-DEPRECATIONS | S |
| `src/printer-dashboard/gateway.fpr:11` | high | imports deprecated `std/httpclient` (alias removed in v0.17.0) | Import the replacement named in STDLIB-DEPRECATIONS | S |
| `src/printer-dashboard/gateway.fpr:17` | high | imports deprecated `std/osnet` (alias removed in v0.17.0) | Import the replacement named in STDLIB-DEPRECATIONS | S |
| `src/printer-dashboard/gateway.fpr:18` | high | imports deprecated `std/osio` (alias removed in v0.17.0) | Import the replacement named in STDLIB-DEPRECATIONS | S |
| `src/printer-host.fpr:10` | high | imports deprecated `std/ownedmqtt` (alias removed in v0.17.0) | Import the replacement named in STDLIB-DEPRECATIONS | S |
| `src/printer-host.fpr:29` | high | imports deprecated `std/resolver` (alias removed in v0.17.0) | Import the replacement named in STDLIB-DEPRECATIONS | S |
| `src/printer-host.fpr:31` | high | imports deprecated `std/mqttsession` (alias removed in v0.17.0) | Import the replacement named in STDLIB-DEPRECATIONS | S |
| `src/printer-telemetry.fpr:5` | high | imports deprecated `std/mqttsession` (alias removed in v0.17.0) | Import the replacement named in STDLIB-DEPRECATIONS | S |
| `src/printer-telemetry.fpr:6` | high | imports deprecated `std/ownedmqtt` (alias removed in v0.17.0) | Import the replacement named in STDLIB-DEPRECATIONS | S |
| `src/printer-telemetry.fpr:12` | high | imports deprecated `std/sockettransport` (alias removed in v0.17.0) | Import the replacement named in STDLIB-DEPRECATIONS | S |
| `src/printer-telemetry.fpr:13` | high | imports deprecated `std/resolver` (alias removed in v0.17.0) | Import the replacement named in STDLIB-DEPRECATIONS | S |
| `src/printer-telemetry.fpr:14` | high | imports deprecated `std/connect` (alias removed in v0.17.0) | Import the replacement named in STDLIB-DEPRECATIONS | S |
| `src/printer-telemetry.fpr:16` | high | imports deprecated `std/watchedtransport` (alias removed in v0.17.0) | Import the replacement named in STDLIB-DEPRECATIONS | S |
| `src/printers.fpr:8` | high | imports deprecated `std/browsermedia` (alias removed in v0.17.0) | Import the replacement named in STDLIB-DEPRECATIONS | S |

### `stale-pin` (1: 1 high)

A pin or toolchain version older than the one the repo (or versions.db) already knows about.

Default suggested fix: Repin to the newest version with tools/fpr-lock.sol (cascade)

| file:line | severity | what's wrong | suggested fix | effort |
|---|---|---|---|---|
| `README.md:7` | high | Extracted from fprisc 8a25e670 and "Tested with Homebrew FP-RISC 0.12.0"; no lock/toolchain pin | Add a toolchain pin (fpr.toml like qrepo) and re-test on 0.18 | S |

### `unsafe-blanket` (6: 5 high, 1 low)

A file-level `unsafe program/module/base/extbase` header marks every binding unsafe and hides real unsafety (STYLE-SWEEP, PROFILES).

Default suggested fix: Move to `profile base, effects.` and give only the genuinely unsafe functions explicit signatures

| file:line | severity | what's wrong | suggested fix | effort |
|---|---|---|---|---|
| `src/printer-dashboard/authservice.fpr:3` | high | Blanket `unsafe base.` marks every binding unsafe and hides real unsafety | Move to `profile base, effects.` and give only the genuinely unsafe functions explicit signatures | M |
| `src/printer-dashboard/care.fpr:4` | high | Blanket `unsafe base.` marks every binding unsafe and hides real unsafety | Move to `profile base, effects.` and give only the genuinely unsafe functions explicit signatures | M |
| `src/printer-host.fpr:2` | high | Blanket `unsafe base.` marks every binding unsafe and hides real unsafety | Move to `profile base, effects.` and give only the genuinely unsafe functions explicit signatures | M |
| `src/printer-telemetry.fpr:3` | high | Blanket `unsafe base.` marks every binding unsafe and hides real unsafety | Move to `profile base, effects.` and give only the genuinely unsafe functions explicit signatures | M |
| `src/printers.fpr:4` | high | Blanket `unsafe base.` marks every binding unsafe and hides real unsafety | Move to `profile base, effects.` and give only the genuinely unsafe functions explicit signatures | M |
| `tests/care.fpr:1` | low | Blanket `unsafe base.` marks every binding unsafe and hides real unsafety | Move to `profile base, effects.` and give only the genuinely unsafe functions explicit signatures | M |

### `unsafe-sig` (1: 1 med)

Functions that carry an explicit `: unsafe` signature. Prefer a `measure` or precondition so the checker can prove the function, or a measured std scheme.

Default suggested fix: Give each a `measure`/precondition so the checker proves it, or move it behind a measured std scheme

| file:line | severity | what's wrong | suggested fix | effort |
|---|---|---|---|---|
| `src/printer-dashboard/gateway.fpr:118` | med | 1 function(s) carry explicit `: unsafe` signatures (first at this line) | Give each a `measure`/precondition so the checker proves it, or move it behind a measured std scheme | M |

### `duplicate-helper` (10: 10 med)

The same top-level name is defined in three or more non-test files. Some hits are sibling modules that share an API name (`open`, `stop`); treat the raw count as an upper bound.

Default suggested fix: Keep one definition in a shared module (or use the std/prelude one) and import it

| file:line | severity | what's wrong | suggested fix | effort |
|---|---|---|---|---|
| `scripts/common.sol` | med | `need` is defined in 3 files: scripts/common.sol, src/printer-host.fpr, src/printer-telemetry.fpr | Keep one definition in a shared module (or use the std/prelude one) and import it | M |
| `scripts/webtest.sol` | med | `request` is defined in 4 files: scripts/webtest.sol, src/printer-dashboard/cameraservice.fpr, src/printer-dashboard/gateway.fpr, src/printer-telemetry.fpr | Keep one definition in a shared module (or use the std/prelude one) and import it | M |
| `src/printer-dashboard/authservice.fpr` | med | `integer` is defined in 3 files: src/printer-dashboard/authservice.fpr, src/printer-host.fpr, src/printers.fpr | Keep one definition in a shared module (or use the std/prelude one) and import it | M |
| `src/printer-dashboard/cameraframe.fpr` | med | `field` is defined in 3 files: src/printer-dashboard/cameraframe.fpr, src/printer-dashboard/careview.fpr, src/printer-host.fpr | Keep one definition in a shared module (or use the std/prelude one) and import it | M |
| `src/printer-dashboard/cameraservice.fpr` | med | `budget` is defined in 3 files: src/printer-dashboard/cameraservice.fpr, src/printer-dashboard/gateway.fpr, src/printer-telemetry.fpr | Keep one definition in a shared module (or use the std/prelude one) and import it | M |
| `src/printer-dashboard/cameraservice.fpr` | med | `initial` is defined in 5 files: src/printer-dashboard/cameraservice.fpr, src/printer-dashboard/care.fpr, src/printer-dashboard/registry.fpr, src/printer-telemetry.fpr, src/printers.fpr | Keep one definition in a shared module (or use the std/prelude one) and import it | M |
| `src/printer-dashboard/cameraservice.fpr` | med | `now` is defined in 3 files: src/printer-dashboard/cameraservice.fpr, src/printer-dashboard/gateway.fpr, src/printer-telemetry.fpr | Keep one definition in a shared module (or use the std/prelude one) and import it | M |
| `src/printer-dashboard/care.fpr` | med | `text` is defined in 5 files: src/printer-dashboard/care.fpr, src/printer-dashboard/gateway.fpr, src/printer-dashboard/presentation.fpr, src/printer-host.fpr, src/printers.fpr | Keep one definition in a shared module (or use the std/prelude one) and import it | M |
| `src/printer-dashboard/careprogram.fpr` | med | `src` is defined in 3 files: src/printer-dashboard/careprogram.fpr, src/printer-dashboard/loginprogram.fpr, src/printer-dashboard/sessionprogram.fpr | Keep one definition in a shared module (or use the std/prelude one) and import it | M |
| `src/printer-dashboard/loginview.fpr` | med | `card` is defined in 3 files: src/printer-dashboard/loginview.fpr, src/printer-dashboard/presentation.fpr, src/printers.fpr | Keep one definition in a shared module (or use the std/prelude one) and import it | M |

### `hal-names` (6: 6 low)

Bare HAL string names (`strlen`, `charAt`, `substr`, `chr`, `strcat`) instead of `Str.*` (DESIGN_PATTERNS §6 D1, proposed).

Default suggested fix: Use `Str.*` (DESIGN_PATTERNS §6 D1, proposed)

| file:line | severity | what's wrong | suggested fix | effort |
|---|---|---|---|---|
| `src/printer-dashboard/authservice.fpr` | low | 5 lines use bare HAL string names (strlen/charAt/substr/chr/strcat) | Use `Str.*` (DESIGN_PATTERNS §6 D1, proposed) | S |
| `src/printer-dashboard/cameraframe.fpr` | low | 7 lines use bare HAL string names (strlen/charAt/substr/chr/strcat) | Use `Str.*` (DESIGN_PATTERNS §6 D1, proposed) | S |
| `src/printer-dashboard/care.fpr` | low | 6 lines use bare HAL string names (strlen/charAt/substr/chr/strcat) | Use `Str.*` (DESIGN_PATTERNS §6 D1, proposed) | S |
| `src/printer-dashboard/gateway.fpr` | low | 6 lines use bare HAL string names (strlen/charAt/substr/chr/strcat) | Use `Str.*` (DESIGN_PATTERNS §6 D1, proposed) | S |
| `src/printer-host.fpr` | low | 9 lines use bare HAL string names (strlen/charAt/substr/chr/strcat) | Use `Str.*` (DESIGN_PATTERNS §6 D1, proposed) | S |
| `src/printers.fpr` | low | 6 lines use bare HAL string names (strlen/charAt/substr/chr/strcat) | Use `Str.*` (DESIGN_PATTERNS §6 D1, proposed) | S |

## Cross-repo items that affect this repo

- **Shared extraction with inventory and logbook**: all three came from fprisc `8a25e670` and still say they were tested on Homebrew FP-RISC 0.12.0, with no `fpr.toml` or lock file (qrepo shows the shape of a pin).
- **The 25 removed std aliases are listed in fprisc** `docs/2026-11-25-STDLIB-DEPRECATIONS.md` (replacements include `std/transport`, `std/tcp`, and others). fprisc itself no longer ships those files.
- qos's Linux SDK job still downloading 0.17.0 is a related toolchain-skew issue, but it does not unblock this tree: even 0.17 has already removed these aliases.

## Suggested pre-v1 fix order

This is a suggested order only. Nothing in this pull request implements it.

1. **Replace the 25 removed std imports (M).** This is a build break on fprisc ≥ 0.17. Follow `docs/2026-11-25-STDLIB-DEPRECATIONS.md` (`std/transport`, `std/tcp`, and the rest).
2. **Pin the toolchain and re-test on 0.18 (S).** Add an `fpr.toml` (qrepo's shape) and drop the README's 0.12.0 claim once it has been re-tested.
3. **Replace blanket `unsafe base.` headers (M).** authservice, care, printer-host, and the other three files.
4. **Cosmetics (S).** Bare HAL names (6 files) and the small `request` helper duplication.

## What was not checked

This catalogue is a mechanical scan plus a sampled fpr 0.18.0 (`84102710`) `--editor-json` pass, and a read of the sites that scan highlighted. It is not a proof, and it is not a runtime test.

**Out of scope for every repo in the survey**

- Mac-only code paths and macOS launchers.
- Native, QEMU and hardware runtime behaviour.
- The Playground archive (652 files, counted only, not catalogued).
- Haskell sources (the fprisc compiler, neomusic, NeoProlog, simple-risc) and other non-fpr/Sol languages.
- Docs snapshots and generated store blobs under `.fpr/`.

**Limits of the scan itself**

- `duplicate-helper` counts any name defined in three or more non-test files, so sibling modules that share an API name (`open`, `stop`, `build`) inflate the total. Treat it as an upper bound.
- List-walk and counting-loop checks match code patterns (a self-recursive definition with `Nil`/`::`, or `+ 1` against a bound). They do not understand when a function is the scheme layer itself (prelude primitives are marked as such where they appeared).
- Dead-code sampling looked only at qos `programs/mods` + `std/` and terra-ii `src/`. A name used from another repo would show up as unreferenced here.
- Compiler type errors from the audit harness were discarded as unreliable (`fpr --stdcheck` still passes those std modules). Only SafetyError results from a root check of fprisc `std/` are reported, and only 53 of 86 std modules returned results in that pass.

- OpenSSL/native runtime and any Mac-only camera/host behaviour were not exercised.
- The 25 deprecated imports were confirmed missing from current fprisc `std/`; a build on 0.18 was not attempted in this pass.

---

Effort key used in the tables: **S** = minutes to an hour, **M** = a focused session, **L** = a multi-PR change. Severity is scaled by file role (library and app code higher; tests, benches and examples lower).
