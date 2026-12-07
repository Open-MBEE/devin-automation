module

public import SessionReport.Api

/-!
# `same-tables EXPECTED ACTUAL`

Exits 0 when two published reports (each a directory of the five YAML tables, or a
`tables-<slug>.json`) decode to the same values.  The comparison is on the decoded tables, so how
the YAML is laid out does not matter; a differing value names its table.

Floats are the same when they are within `floatTolerance` of each other, relative to the larger:
two spellings of one decimal (`0.3`, `3e-1`) can decode to adjacent floats, far closer than two
values the tables can tell apart at their six decimals.
-/

open SessionReport

/-- Relative distance under which two floats are one value: a few thousand rounding units. -/
def floatTolerance : Float := 1e-12

/-- Equal, both NaN, or both finite and within `floatTolerance`: an infinity is only itself. -/
def sameFloat (a b : Float) : Bool :=
  a == b || (a.isNaN && b.isNaN) ||
    (a.isFinite && b.isFinite && (a - b).abs ≤ floatTolerance * max a.abs b.abs)

/-- The float after `a`: what a second spelling of one decimal can decode to. -/
def nextFloat (a : Float) : Float := Float.ofBits (a.toBits + 1)

-- Unequal floats inside the tolerance are the same; just outside it they are not.
#guard 0.3 != nextFloat 0.3 && sameFloat 0.3 (nextFloat 0.3) && sameFloat (nextFloat 4.96) 4.96
#guard sameFloat 1 (1 + 5e-13) && !sameFloat 1 (1 + 2e-12)
#guard sameFloat 0 0 && sameFloat (0/0) (0/0) && sameFloat (1/0) (1/0)
#guard !sameFloat 4.96 4.9600001 && !sameFloat (1/0) 4.96 && !sameFloat 4.96 (1/0)
#guard !sameFloat (1/0) (-1/0) && !sameFloat (0/0) 4.96 && !sameFloat (0/0) (1/0)

def sameRows {α : Type} (same : α → α → Bool) (a b : Array α) : Bool :=
  a.size == b.size && (a.zip b).all fun (x, y) => same x y

/-- The float fields within tolerance, every other field equal. -/
def sameProjectTotal (a b : ProjectTotal) : Bool :=
  sameFloat a.acus_in_window b.acus_in_window && sameFloat a.acus_spilling b.acus_spilling &&
  sameFloat a.acus_older b.acus_older &&
  { a with acus_in_window := 0, acus_spilling := 0, acus_older := 0 } ==
    { b with acus_in_window := 0, acus_spilling := 0, acus_older := 0 }

/-- The float field within tolerance, every other field equal. -/
def sameSession (a b : Session) : Bool :=
  sameFloat a.acus b.acus && { a with acus := 0 } == { b with acus := 0 }

/-- The names of the tables whose values differ. -/
def differing (a b : Tables) : List String :=
  [("report", a.report == b.report),
   ("project_totals", sameRows sameProjectTotal a.project_totals b.project_totals),
   ("working_by_day", a.working_by_day == b.working_by_day),
   ("sessions", sameRows sameSession a.sessions b.sessions),
   ("session_days", a.session_days == b.session_days)]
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
