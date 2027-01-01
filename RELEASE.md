# Printer release notes

## Unreleased · 24 December 2026

The [project manifest](fpr.toml) reports **0.1.0**. These notes describe the
source at `837bd9d` plus the FP-RISC 0.24.0 and declarative `fpr.toml`
migration. No tagged GitHub release has been published.

### Installing and checking a checkout

Printer now uses a declarative `fpr.toml` manifest targeting **FP-RISC 0.24.0**
and links OpenSSL 3 for TLS and Ed25519 signature verification.

```sh
fprmeta install 0.24.0
fpr check
fpr sol project.sol build
fpr sol project.sol test
```

### Architecture, safety and tooling changes

- **Declarative `fpr.toml` and FP-RISC 0.24.0 migration.** The repo previously
  relied on ad-hoc `fpr build src/printer-host.fpr -o build/printer` flags and
  pre-0.17 stdlib/untyped-actor APIs, which broke as FP-RISC moved to typed
  actors, `Record { ... }` types, and `Live.projected` + `Mvu.run`. Adding
  `fpr.toml` makes `fpr check`, `fpr build`, and `fpr test` work directly from
  the root, while `project.sol` layers the OpenSSL 3 flags cleanly on top.
  `gateway.fpr`'s `readProxyHead` was also rewritten with `Sys.loop` so the
  HTTP gateway checks cleanly with zero `unsafe` blocks, and `care.fpr` dropped
  its module-wide `unsafe base.`.
- **Type-level refinements across frame buffers, UI, telemetry and care.**
  Unchecked integer bounds on camera frame buffers, progress bars, polling
  intervals, and maintenance schedules previously relied on scattered ad-hoc
  checks. Adding `Refine` types in `resourcecore.fpr`, `framebuffer.fpr`,
  `presentation.fpr`, `care.fpr`, and `printers.fpr` pushes those invariants
  into the type checker:
  ```fpr
  # src/printer-dashboard/resourcecore.fpr & framebuffer.fpr
  FrameSize = Refine (n : Int | n >= 4 and n <= 4194304).
  BackoffMs = Refine (ms : Int | ms >= 1000 and ms <= 30000).
  FrameHost.create : R.FrameSize -> Result Int String .

  # src/printer-dashboard/presentation.fpr & src/printers.fpr
  Percent = Refine (n : Int | n >= 0 and n <= 100).
  DecimalPlaces = Refine (p : Int | p == 0 or p == 1).
  PollMs = Refine (ms : Int | ms >= 250 and ms <= 10000).
  ```
- **Camera and snapshot failure visibility (`837bd9d`).** Immediate camera
  connection or snapshot errors used to clear on reconnect retries before the
  browser's stats poll could observe them, leaving the UI blank instead of
  explaining why the feed was down. `cameraservice.fpr` now retains the last
  failure across disconnects and retries until a fresh frame clears it.
- **Linear atomic save transaction for the workshop care log (`8b6d229`).**
  `care.fpr` previously saved logs through nested `Err` branches that could
  leave stray `.tmp` or `.bak.tmp` files behind if a step failed or a path
  forgot cleanup. Saves now thread linear `Staging`/`Staged` tokens so every
  path after `begin` must either `publish` or `abort` at compile time, and
  failed saves clean up temporary files:
  ```fpr
  # src/printer-dashboard/care.fpr — linear tokens prevent forgotten cleanup
  Staging 1 = Type (Staging String).
  Staged  1 = Type (Staged String).

  case begin path raw of
      NotBegun why -> Err why
    | Begun staging -> case stage staging of
        Blocked held why -> abort held why
      | Ready staged -> publish staged
  ```
- **Pure `update` with `Live.Run` commands (`1c549e4`, `6b87c12`).** Reading
  the snapshot, registry, and maintenance log inside `update` blocked the UI
  event loop on every event. Reads and log saves now run asynchronously via
  `Live.Run` (`HostRefreshed` / `CareDone`), with monotonic revision checks
  (`notes.state.rev >= m.care.rev` and `generated_at >= m.generated`) so
  out-of-order replies never roll back newer state.

### Earlier milestones

| Date | Change |
| --- | --- |
| 11 December | Removed unneeded `unsafe` marks (`a2b3afc`) after the pre-v1 style and safety audit (`0267f6c`). |
| 29 November | Linear care-log save transaction (`8b6d229`) and pure `update` via `Live.Run` (`1c549e4`). |
| 31 October | Initial standalone extraction (`19870ba`) with Sol build and Ed25519 gateway test suite. |
