#!/usr/bin/env sol
C = use "../scripts/common".
W = use "../scripts/webtest".
D = use "../scripts/demo".
J = use "std/jsondoc".
H = use "sol/lib/http".
cookie response = case H.header "set-cookie" (W.headers response) of
    line :: rest -> (Str.split 59 line) ! 0
  | [] -> error "missing authentication cookie".
field key value = C.need (J.text (C.need (J.get key value))).
post origin path cookies value = W.request "POST" "{origin}{path}"
  ([("origin",origin),("content-type","application/json")] + if cookies == "" then [] else [("cookie",cookies)]) (J.render value).
runChecks u =
  _ = C.setup Unit;
  _ = C.command ["fpr","build","tests/care.fpr","-o","build/care-check"];
  policy = C.command ["./build/care-check"];
  _ = C.check "care policy failed" (Str.contains "printer care policy: passed" policy);
  _ = C.command ["fpr","build","tests/filament.fpr","-o","build/filament-check"];
  filament = C.command ["./build/filament-check"];
  _ = C.check "filament ledger failed" (Str.contains "printer filament ledger: ok" filament);
  scratch = tempDir "printer-test";
  openssl = D.create scratch;
  root = C.need (IO.cwd Unit);
  job = W.start ["{root}/build/printer","--demo","--port=0","--address=127.0.0.1","--origin=http://127.0.0.1",
    "--auth={scratch}/auth.json","--store={scratch}/printer.kvlog"] scratch "{scratch}/server.log";
  _ = sleepMs 300;
  port = W.ready "{scratch}/server.log" "gateway-ready " 300;
  origin = "http://127.0.0.1:{port}";
  health = W.get "{origin}/health";
  _ = C.check "gateway health failed" (W.status health == 200 and W.body health == "ok\n");
  locked = W.get "{origin}/api/status";
  _ = C.check "telemetry exposed without login" (W.status locked == 401);
  login = W.get "{origin}/";
  _ = C.check "login page failed" (W.status login == 200 and Str.contains "Print room" (W.body login));
  challenge = post origin "/auth/challenge" "" (J.JObj []);
  _ = C.check "challenge refused" (W.status challenge == 200);
  parsed = C.need (J.parse (W.body challenge));
  _ = C.writeText "{scratch}/message" (field "message" parsed);
  _ = C.command [openssl,"pkeyutl","-sign","-rawin","-inkey","{scratch}/demo-key.pem","-in","{scratch}/message","-out","{scratch}/signature"];
  proof = J.JObj [("id",J.JStr (field "id" parsed)),("signature",J.JStr (Base64.encode (C.readBytesNow "{scratch}/signature")))];
  verified = post origin "/auth/verify" (cookie challenge) proof;
  _ = C.check "Ed25519 login failed" (W.status verified == 200);
  session = cookie verified;
  status = W.request "GET" "{origin}/api/status" [("cookie",session)] "";
  _ = C.check "authenticated demo telemetry failed" (W.status status == 200 and Str.contains "Native demo printer" (W.body status));
  replay = post origin "/auth/verify" (cookie challenge) proof;
  _ = C.check "one-use challenge was replayable" (W.status replay == 400);
  logout = post origin "/auth/logout" session (J.JObj []);
  _ = C.check "logout failed" (W.status logout == 200);
  revoked = W.request "GET" "{origin}/api/status" [("cookie",session)] "";
  _ = C.check "logged-out session retained access" (W.status revoked == 401);
  _ = C.need (Proc.cancel job);
  _ = C.writeText "evidence/care-checks.log" policy;
  _ = C.writeText "evidence/filament-checks.log" filament;
  C.report "evidence/results.json" (J.JObj [("passed",J.JBool True),("runner",J.JStr "Sol"),
    ("checks",J.JArr (List.map J.JStr ["care policy","filament ledger","native gateway health","unauthenticated refusal","login page","Ed25519 challenge/sign/verify",
      "authenticated demo telemetry","challenge replay refusal","logout/revocation","owned cleanup"])),
    ("livePrintersTested",J.JBool False)]).
>! runChecks Unit.
