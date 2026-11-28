#!/usr/bin/env sol
C = use "scripts/common".
D = use "scripts/demo".
build u =
  _ = C.setup Unit;
  home = C.fprHome Unit;
  openssl = C.package "openssl@3";
  extra = ["--with","{home}/machine/unix/tls_openssl.c","--with","{home}/machine/unix/crypto_openssl.c",
    "--cflag","-I{openssl}/include","--link","-L{openssl}/lib","--link","-lssl","--link","-lcrypto"];
  _ = print (C.command (["fpr","build","src/printer-host.fpr","-o","build/printer"] + extra));
  Unit.
start arguments =
  _ = build Unit;
  C.live (["./build/printer"] + arguments).
>! case args Unit of
    ["build"] -> build Unit
  | "run" :: arguments -> _ = start arguments; Unit
  | ["demo"] -> _ = D.ensure Unit; _ = start ["--demo","--auth=data/auth.json","--store=data/printer.kvlog"]; Unit
  | ["test"] -> _ = build Unit; print (C.command ["sol","tests/check.sol"])
  | other -> print "Usage: sol project.sol build | run [application flags] | demo | test".
