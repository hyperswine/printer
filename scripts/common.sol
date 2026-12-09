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

package name = Str.trim (command ["brew", "--prefix", name]).
# the toolchain's home: FPR_HOME, else the home `fpr doctor` reports (a fprmeta
# toolchain, a release archive and a checkout alike)
fprHome u = case unwrap (Env.get "FPR_HOME") of
    EnvText path -> path
  | EnvMissing ->
      homes = List.filter (fn line -> Str.startsWith "home " line) (List.map Str.trim (Str.split 10 (command ["fpr", "doctor"])));
      case homes of
          line :: _ -> Str.trim (Str.slice line 5 (Str.len line))
        | [] -> error "fpr doctor reports no toolchain home".
qosHome u = "{package "qos-portable"}/libexec/qos-portable".
