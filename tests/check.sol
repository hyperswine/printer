#!/usr/bin/env sol
C = use "../scripts/common".
W = use "../scripts/webtest".
D = use "../scripts/demo".
J = use "std/jsondoc".
H = use "sol/lib/http".
cookie response = case H.header "set-cookie" (W.headers response) of
    line :: rest -> (String.split 59 line) ! 0
  | [] -> error "missing authentication cookie".
field key value = C.need (J.text (C.need (J.get key value))).
post origin path cookies value = W.request "POST" "{origin}{path}"
  ([("origin",origin),("content-type","application/json")] + if cookies == "" then [] else [("cookie",cookies)]) (J.render value).
runChecks u =
  C.setup Unit;
  _ = C.command ["fpr","build","tests/care.fpr","-o","build/care-check"];
  policy = C.command ["./build/care-check"];
  C.check "care policy failed" (String.contains "printer care policy: passed" policy);
  _ = C.command ["fpr","build","tests/camera.fpr","-o","build/camera-check"];
  C.check "camera diagnostics failed" (String.contains "camera diagnostics: passed" (C.command ["./build/camera-check"]));
  _ = C.command ["fpr","build","tests/registry.fpr","-o","build/registry-check"];
  C.check "registry replies failed" (String.contains "registry typed replies: passed" (C.command ["./build/registry-check"]));
  scratch = tempDir "printer-test";
  openssl = D.create scratch;
  root = C.need (IO.cwd Unit);
  job = W.start ["{root}/build/printer","--demo","--port=0","--address=127.0.0.1","--origin=http://127.0.0.1",
    "--auth={scratch}/auth.json","--store={scratch}/printer.kvlog"] scratch "{scratch}/server.log";
  sleepMs 300;
  port = W.ready "{scratch}/server.log" "gateway-ready " 300;
  origin = "http://127.0.0.1:{port}";
  health = W.get "{origin}/health";
  C.check "gateway health failed" (W.status health == 200 and W.body health == "ok\n");
  locked = W.get "{origin}/api/status";
  C.check "telemetry exposed without login" (W.status locked == 401);
  login = W.get "{origin}/";
  C.check "login page failed" (W.status login == 200 and String.contains "Print room" (W.body login));
  challenge = post origin "/auth/challenge" "" (J.JObj []);
  C.check "challenge refused" (W.status challenge == 200);
  parsed = C.need (J.parse (W.body challenge));
  C.writeText "{scratch}/message" (field "message" parsed);
  _ = C.command [openssl,"pkeyutl","-sign","-rawin","-inkey","{scratch}/demo-key.pem","-in","{scratch}/message","-out","{scratch}/signature"];
  proof = J.JObj [("id",J.JStr (field "id" parsed)),("signature",J.JStr (Base64.encode (C.readBytesNow "{scratch}/signature")))];
  verified = post origin "/auth/verify" (cookie challenge) proof;
  C.check "Ed25519 login failed" (W.status verified == 200);
  session = cookie verified;
  status = W.request "GET" "{origin}/api/status" [("cookie",session)] "";
  C.check "authenticated demo telemetry failed" (W.status status == 200 and String.contains "Native demo printer" (W.body status));
  replay = post origin "/auth/verify" (cookie challenge) proof;
  C.check "one-use challenge was replayable" (W.status replay == 400);
  logout = post origin "/auth/logout" session (J.JObj []);
  C.check "logout failed" (W.status logout == 200);
  revoked = W.request "GET" "{origin}/api/status" [("cookie",session)] "";
  C.check "logged-out session retained access" (W.status revoked == 401);
  C.need (Proc.cancel job);
  C.writeText "evidence/care-checks.log" policy;
  C.report "evidence/results.json" (J.JObj [("passed",J.JBool True),("runner",J.JStr "Sol"),
    ("checks",J.JArr (List.map J.JStr ["care policy","native gateway health","unauthenticated refusal","login page","Ed25519 challenge/sign/verify",
      "authenticated demo telemetry","challenge replay refusal","logout/revocation","owned cleanup"])),
    ("livePrintersTested",J.JBool False)]).
>! runChecks Unit.
