# Extraction provenance

Upstream: https://github.com/hyperswine/fprisc

Application revision: `8a25e670b5a7edf52f1286d294b0d14d053d98dc`.

Application inputs:

- `examples/printer-host.fpr`
- `examples/printers.fpr`
- `examples/printer-telemetry.fpr`
- `examples/printer-dashboard/*.fpr`
- `tests/printer_care.fpr`

Local changes:

- Package the application in its own repository and retain its original behavior.
- Add Sol build/launch/test orchestration and isolated, ignored data directories.
- Resolve app-local imports within this repository and standard modules through installed toolchain homes.
- Default persistent application files to `data/`; preserve explicit path flags.
- Extract all native dashboard modules, use app-local imports, and default the configured origin to loopback.
- Generate demo identities locally; copy no upstream allowlist, production printer configuration, private keys or access codes.
- Omit the optional external RTSPS snapshot adapter.

Generated artifacts and test captures are not upstream source; reports identify the checks actually run.
