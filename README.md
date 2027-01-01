# Printer

The native Printer Host, telemetry collector, dashboard, authentication, shared camera services and care/print log extracted into one application repository.

## Install and run

Declarative `fpr.toml` project tested with FP-RISC 0.24.0 on macOS ARM64.

```sh
git clone https://github.com/hyperswine/printer.git
cd printer
fpr check
fpr sol project.sol build
fpr sol project.sol demo
```

Open http://127.0.0.1:6730/ and select the generated `data/demo-key.pem` in the login page. Demo mode uses a synthetic printer and does not connect to physical printers. The demo identity and persistent app state remain in ignored `data/`.

For a real deployment, supply your own public Ed25519 allowlist and printer configuration:

```sh
fpr sol project.sol run --auth=/private/path/auth.json --config=/private/path/printers.json \
  --credentials-env-file=/private/path/printer-credentials.env --store=data/printer.kvlog
```

See `config/printers.example.json`. Supply actual access codes at runtime through the selected environment variables or the private credentials file. The original native JPEG camera path is retained. The upstream optional Python/FFmpeg X1C RTSPS snapshot adapter is not included; its external decoder is a separate integration.

## Test

```sh
fpr sol project.sol test
```

Or run `fpr check` / `fpr test` directly once `build/printer` is built with OpenSSL (`fpr sol project.sol build`).

The extracted upstream care-policy suite passes. Sol tests create a fresh temporary Ed25519 identity, start the native demo gateway, check health/login/unauthenticated refusal, sign and verify a real challenge, read protected demo telemetry, reject challenge replay, then verify logout/revocation. No physical printer or production configuration is used.

Builds can take several minutes for the larger applications. Build/test commands have explicit deadlines and return a failure when a child process fails. Generated binaries, caches, data, keys and raw logs are excluded from Git.

## Build tools

All project orchestration and test scripts are **Sol**. There are no Makefiles, Python or Node scripts.

The application is built directly with `fpr build`; its ordinary native executable runs without Sol. Sol drives builds, tests and the optional launcher. Native builds still need Xcode Command Line Tools; standard filesystem utilities are used to prepare directories. Test HTTP requests use Sol's linked libcurl backend, with no curl executable.

OpenSSL 3's native C adapters provide TLS and signature verification. The OpenSSL executable is used only for demo/test key generation and signing; the running printer host launches no helper processes. The native application serves its generated browser scripts directly.

## Scripting

Scripts around this project (build, test, release and other tooling) are written in [Sol](https://github.com/hyperswine/fprisc), the scripting language of the FP-RISC toolchain, and run with `sol script.sol`. Write new scripts in Sol only: no new Bash or Python scripts.

## Source and license

Extracted from [hyperswine/fprisc](https://github.com/hyperswine/fprisc/tree/8a25e670b5a7edf52f1286d294b0d14d053d98dc) at `8a25e670b5a7edf52f1286d294b0d14d053d98dc`. See [ORIGIN.md](ORIGIN.md) for the source map and local changes, and [LICENSE](LICENSE) for the upstream MIT license. No existing application data, private credentials, deployed host configuration or original source checkout is required.
