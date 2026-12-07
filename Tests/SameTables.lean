module

public import SessionReport.Api

/-!
# `same-tables EXPECTED ACTUAL`

Exits 0 when two published reports (each a directory of the five YAML tables, or a
`tables-<slug>.json`) decode to the same values.  The comparison is on the decoded tables, so how
the YAML is laid out does not matter; a differing value names its table.
-/

open SessionReport L4YAML

/-- The names of the tables whose values differ. -/
def differing (a b : Tables) : List String :=
  [("report", toYaml a.report == toYaml b.report),
   ("project_totals", toYaml a.project_totals == toYaml b.project_totals),
   ("working_by_day", toYaml a.working_by_day == toYaml b.working_by_day),
   ("sessions", toYaml a.sessions == toYaml b.sessions),
   ("session_days", toYaml a.session_days == toYaml b.session_days)]
    |>.filterMap fun (name, same) => if same then none else some name

public def main (args : List String) : IO UInt32 := do
  match args with
  | [expected, actual] =>
    match differing (← readTables expected) (← readTables actual) with
    | [] => IO.println s!"same tables: {expected} and {actual}"; return 0
    | names =>
      IO.eprintln s!"{actual} differs from {expected} in: {", ".intercalate names}"
      return 1
  | _ => IO.eprintln "usage: same-tables EXPECTED ACTUAL"; return 2
