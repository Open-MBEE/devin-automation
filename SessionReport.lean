module

public import SessionReport.Api
public import SessionReport.Str
public import SessionReport.Time
public import SessionReport.Raw
public import SessionReport.Build
public import SessionReport.Filter

/-!
# SessionReport — the Devin session report

The whole library: the published tables (`SessionReport.Api`) and what computes them from the
collector output (`SessionReport.Raw`, `SessionReport.Build`, `SessionReport.Filter`).

A package that only reads or writes published reports imports `SessionReport.Api`, the slim
public root: the typed tables and their file reading and writing, without the builder this
umbrella additionally brings.
-/
