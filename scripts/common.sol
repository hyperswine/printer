P = use "sol/lib/project".

need r = P.need r.
check why yes = P.check why yes.
command argv = P.command argv.
observe argv = P.observe argv.
live argv = P.live argv.
readBytesNow path = P.readBytesNow path.
writeBytesNow path bytes = P.writeBytesNow path bytes.
writeText path text = P.writeText path text.
report path value = P.report path value.
setup u = P.setup u.

package name =
  ProcessResult arm _ _ = observe ["/bin/test", "-d", "/opt/homebrew/opt/{name}"];
  if arm == 0 then "/opt/homebrew/opt/{name}" else
  ProcessResult intel _ _ = observe ["/bin/test", "-d", "/usr/local/opt/{name}"];
  if intel == 0 then "/usr/local/opt/{name}" else
  String.trim (command ["brew", "--prefix", name]).
fprHome u = case unwrap (Env.get "FPR_HOME") of EnvText path -> path | EnvMissing -> "{package "fprisc"}/libexec/fprisc".
qosHome u = "{package "qos-portable"}/libexec/qos-portable".
