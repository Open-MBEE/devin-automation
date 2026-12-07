module

public import SessionReport.Schema

@[expose] public section

/-!
# Session report — reading and writing the published tables

A published report is a directory of five YAML tables (`reports/<slug>/*.yaml`), one per field of
`SessionReport.Tables`, or the `tables-<slug>.json` that `session-report build` writes beside them.
-/

open L4YAML L4YAML.Schema L4YAML.Schema.Dump

namespace SessionReport

def directives : Array Directive := #[.yaml "1.2"]

/-- Write one table as `<dir>/<name>.yaml`, a YAML 1.2 document. -/
def writeTable {α : Type} [ToYaml α] (dir : System.FilePath) (name : String) (v : α) : IO Unit := do
  let text := dumpTypedDocument v {} directives
  IO.FS.writeFile (dir / (name ++ ".yaml")) (text ++ "\n")

/-- Write the five tables under `dir`, creating it. -/
def writeTables (dir : System.FilePath) (t : Tables) : IO Unit := do
  IO.FS.createDirAll dir
  writeTable dir "report" t.report
  writeTable dir "project_totals" t.project_totals
  writeTable dir "working_by_day" t.working_by_day
  writeTable dir "sessions" t.sessions
  writeTable dir "session_days" t.session_days

/-- The five tables of a published report directory (`reports/<slug>/*.yaml`) or of a `tables-<slug>.json`. -/
def readTables (p : System.FilePath) : IO Tables := do
  if p.extension == some "json" then
    match parseAs ReportFile (← IO.FS.readFile p) with
    | .error e => throw (IO.userError s!"{p}: not a tables JSON of the session-report schema: {e}")
    | .ok f => return f.tables
  let table {α : Type} [FromYaml α] (name : String) : IO α := do
    let f := p / (name ++ ".yaml")
    match parseAs α (← IO.FS.readFile f) with
    | .error e => throw (IO.userError s!"{f}: {e}")
    | .ok v => pure v
  return { report := ← table "report", project_totals := ← table "project_totals", working_by_day := ← table "working_by_day",
           sessions := ← table "sessions", session_days := ← table "session_days" }

end SessionReport

end
