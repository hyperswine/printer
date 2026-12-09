# Extraction provenance

Upstream: https://github.com/hyperswine/fprisc

Application revision: `d992545670eb7a52f75724278763ecb07370d268` (re-extracted 2026-12-09; first extracted at `8a25e670b5a7edf52f1286d294b0d14d053d98dc`).

Application inputs:

- `examples/printer-host.fpr`
- `examples/printers.fpr`
- `examples/printer-telemetry.fpr`
- `examples/printer-dashboard/*.fpr`
- `examples/lib/mjpeg.fpr`
- `tests/printer_care.fpr`
- `tests/printer_filament.fpr`

Local changes:

- Package the application in its own repository and retain its original behavior.
- Add Sol build/launch/test orchestration and isolated, ignored data directories.
- Resolve app-local imports within this repository and standard modules through installed toolchain homes.
- Default persistent application files to `data/`; preserve explicit path flags.
- Extract all native dashboard modules, use app-local imports, and default the configured origin to loopback.
- Generate demo identities locally; copy no upstream allowlist, production printer configuration, private keys or access codes.
- Omit the optional external RTSPS snapshot adapter.
- Keep `update` pure: the registry, care and clock reads, a care change, a confirmed cancel and a spaghetti-check request run as `Live.Run` commands; the care log saves as a linear begin/stage/publish transaction; sessions use the std/live session helpers.

Re-extraction merges upstream's changes since the previous revision with this repository's own (a three-way merge), so the local changes above and later local commits are kept.

Generated artifacts and test captures are not upstream source; reports identify the checks actually run.
