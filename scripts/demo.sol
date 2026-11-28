# Generate an isolated Ed25519 demo identity with the OpenSSL dependency.
# Private keys stay in ignored data/ or an attempt-owned test directory.
C = use "common".
J = use "std/jsondoc".
P = use "sol/lib/proc".
create dir =
  openssl = "{C.package "openssl@3"}/bin/openssl";
  _ = C.command [openssl,"genpkey","-algorithm","ED25519","-out","{dir}/demo-key.pem"];
  _ = C.command [openssl,"pkey","-in","{dir}/demo-key.pem","-pubout","-outform","DER","-out","{dir}/demo-public.der"];
  public = C.readBytesNow "{dir}/demo-public.der";
  _ = C.check "invalid Ed25519 public-key encoding" (Bytes.len public == 44);
  raw = C.need (Bytes.slice 12 32 public);
  _ = C.report "{dir}/auth.json" (J.JArr [J.JObj [("algorithm",J.JStr "Ed25519"),("name",J.JStr "Local demo"),("public_key",J.JStr (Hex.encode raw))]]);
  openssl.
ensure u =
  _ = C.setup Unit;
  ProcessResult code out err = C.observe ["/bin/test","-f","data/demo-key.pem"];
  _ = if code == 0 then Unit else _ = create "data"; Unit;
  print "Local demo key: data/demo-key.pem (select it in the browser login; do not publish it)".
