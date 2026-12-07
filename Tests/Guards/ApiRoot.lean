module

public import SessionReport.Api
meta import Lean.Elab.Command

/-!
# The consumer root `SessionReport.Api` (guard)

This module reaches the library through `public import SessionReport.Api` alone, the way a
downstream package does, and checks the two claims that root makes:

1. every name a consumer is told to use resolves through that one import, and the
   `FromYaml`/`ToYaml` deriving handlers are registered for the importer;
2. the modules of this package in its import closure are exactly the pinned ones, and no module
   of package `Curl` is in it — the umbrella `SessionReport` adds the builder, and only the
   `session-report` executable needs libcurl.  (This is about modules: Lake still compiles the
   `Curl` wrapper archive for any executable of a package that requires this one.)

The closure is read off this module's own environment header, so it is the set of modules Lean
loaded, not a list of `import` lines.
-/

@[expose] public section

namespace Tests.Guards.ApiRoot

open SessionReport

/-! ## 1. The names resolve -/

def read (dir : System.FilePath) : IO Tables := readTables dir
def write (dir : System.FilePath) (t : Tables) : IO Unit := writeTables dir t
def writeHeader (dir : System.FilePath) (h : Header) : IO Unit := writeTable dir "report" h
def yamlDirectives : Array L4YAML.Directive := directives
def header (t : Tables) : Header := t.report
def kind (h : Header) : Kind := h.kind
def totals (t : Tables) : Array ProjectTotal := t.project_totals
def working (t : Tables) : Array WorkingByDay := t.working_by_day
def sessions (t : Tables) : Array Session := t.sessions
def scope (s : Session) : AcusScope := s.acus_scope
def pullRequests (s : Session) : Array PullRequest := s.prs_opened
def sessionDays (t : Tables) : Array SessionDay := t.session_days
def fileTables (f : ReportFile) : Tables := f.tables
def parsedSessions (s : String) : Except L4YAML.YamlError (Array Session) := L4YAML.parseAs (Array Session) s
def parsedFile (s : String) : Except L4YAML.YamlError ReportFile := L4YAML.parseAs ReportFile s
def value (t : Tables) : L4YAML.YamlValue := L4YAML.toYaml t
def dumped (h : Header) : String := L4YAML.Schema.Dump.dumpTyped h

/-- A consumer's own row type, derived through this import alone. -/
structure Selection where
  projects : Array String
  kind : Kind
deriving L4YAML.Schema.FromYaml, L4YAML.Schema.ToYaml

/-! ## 2. The closure is slim -/

/-- The modules of this package a consumer of `SessionReport.Api` loads, the root included. -/
def expectedModules : List Lean.Name :=
  [`SessionReport.Api, `SessionReport.Schema, `SessionReport.Tables]

open Lean Elab Command in
run_cmd do
  let mods := (← getEnv).header.moduleNames
  let own := (mods.filter (`SessionReport).isPrefixOf).qsort (·.toString < ·.toString) |>.toList
  if own != expectedModules then
    throwError "the import closure of `SessionReport.Api` moved.\nexpected: {expectedModules}\ngot: {own}"
  let curl := mods.filter (`Curl).isPrefixOf
  unless curl.isEmpty do
    throwError "`SessionReport.Api` loads package Curl: {curl}"

end Tests.Guards.ApiRoot

end
