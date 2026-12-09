# Printer

The native Printer Host, telemetry collector, dashboard, authentication, shared camera services and care/print log extracted into one application repository.

## Install and run

Needs FP-RISC 0.19.0 or later; until 0.19.0 is released, `fpr` and `sol` built from fprisc `main` at `d9925456` or later. The source declares records with `Record`, which 0.18.0 does not parse. Tested on macOS ARM64 with fprisc `d9925456`.

```sh
brew install hyperswine/tap/fprisc openssl@3
git clone https://github.com/hyperswine/printer.git
cd printer
sol project.sol build
sol project.sol demo
```

Open http://127.0.0.1:6730/ and select the generated `data/demo-key.pem` in the login page. Demo mode uses a synthetic printer and does not connect to physical printers. The demo identity and persistent app state remain in ignored `data/`.

For a real deployment, supply your own public Ed25519 allowlist and printer configuration:

```sh
sol project.sol run --auth=/private/path/auth.json --config=/private/path/printers.json \
  --credentials-env-file=/private/path/printer-credentials.env --store=data/printer.kvlog
```

See `config/printers.example.json`. Supply actual access codes at runtime through the selected environment variables or the private credentials file. The native JPEG camera path (`"camera": "bambu-jpeg"`) and the native H.264 path for X1C/X2D cameras (`"camera": "bambu-rtsps-h264"`, decoded in the browser) are included. The upstream optional Python/FFmpeg X1C RTSPS snapshot adapter is not included; its external decoder is a separate integration.

A signed-in tab can cancel a running print (ask, then confirm) and ask for a spaghetti check of one camera picture. The check needs a detector service at `--print-check` (default `http://127.0.0.1:6740`, `off` for none); none ships here. Filament left on each spool is read from a ledger file at `--filament-ledger` (default beside the store) when one is present. Demo mode offers neither cancel nor the spaghetti check.

## Test

```sh
sol project.sol test
```

The extracted upstream care-policy and filament-ledger suites pass. Sol tests create a fresh temporary Ed25519 identity, start the native demo gateway, check health/login/unauthenticated refusal, sign and verify a real challenge, read protected demo telemetry, reject challenge replay, then verify logout/revocation. No physical printer or production configuration is used.

Builds can take several minutes for the larger applications. Build/test commands have explicit deadlines and return a failure when a child process fails. Generated binaries, caches, data, keys and raw logs are excluded from Git.

## Build tools

All project orchestration and test scripts are **Sol**. There are no Makefiles, Python or Node scripts.

The application is built directly with `fpr build`; its ordinary native executable runs without Sol. Sol drives builds, tests and the optional launcher. Native builds still need Xcode Command Line Tools; standard filesystem utilities are used to prepare directories. Test HTTP requests use Sol's linked libcurl backend, with no curl executable.

OpenSSL 3's native C adapters provide TLS and signature verification. The OpenSSL executable is used only for demo/test key generation and signing; the running printer host launches no helper processes. The native application serves its generated browser scripts directly.

## Source and license

Extracted from [hyperswine/fprisc](https://github.com/hyperswine/fprisc/tree/d992545670eb7a52f75724278763ecb07370d268) at `d992545670eb7a52f75724278763ecb07370d268` (first extracted at `8a25e670b5a7edf52f1286d294b0d14d053d98dc`). See [ORIGIN.md](ORIGIN.md) for the source map and local changes, and [LICENSE](LICENSE) for the upstream MIT license. No existing application data, private credentials, deployed host configuration or original source checkout is required.
