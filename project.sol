#!/usr/bin/env sol
C = use "scripts/common".
D = use "scripts/demo".
build u =
  C.setup Unit;
  home = C.fprHome Unit;
  openssl = C.package "openssl@3";
  extra = ["--with","{home}/machine/unix/tls_openssl.c","--with","{home}/machine/unix/crypto_openssl.c",
    "--cflag","-I{openssl}/include","--link","-L{openssl}/lib","--link","-lssl","--link","-lcrypto"];
  print (C.command (["fpr","build"] + extra)).
start arguments =
  build Unit;
  C.live (["./build/printer"] + arguments).
>! case args Unit of
    ["build"] -> build Unit
  | "run" :: arguments -> start arguments >> Unit
  | ["demo"] -> D.ensure Unit >> start ["--demo","--auth=data/auth.json","--store=data/printer.kvlog"] >> Unit
  | ["test"] -> build Unit >> print (C.command ["fpr","test"])
  | other -> print "Usage: fpr sol project.sol build | run [application flags] | demo | test".
