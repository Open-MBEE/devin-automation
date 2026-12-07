module

public import SessionReport.Schema
public import SessionReport.Tables

/-!
# SessionReport — the public API root for consumers

`public import SessionReport.Api` is the import for a package that *uses* published session
reports: it brings the typed tables and their file reading and writing, and nothing else of this
package.

## What it offers

- **The tables**: `SessionReport.Tables` and its five row types `SessionReport.Header`
  (`report`), `SessionReport.ProjectTotal` (`project_totals`), `SessionReport.WorkingByDay`
  (`working_by_day`), `SessionReport.Session` (`sessions`, with `SessionReport.PullRequest`) and
  `SessionReport.SessionDay` (`session_days`); the enumerations `SessionReport.Kind` and
  `SessionReport.AcusScope`; `SessionReport.ReportFile`, the `tables-<slug>.json` of
  `session-report build`.  Each has `L4YAML.Schema.FromYaml`, and each table has
  `L4YAML.Schema.ToYaml` (`SessionReport.Schema`).
- **Reading**: `SessionReport.readTables`, the five tables of a `reports/<slug>/` directory or of
  a `tables-<slug>.json` (`SessionReport.Tables`).
- **Writing**: `SessionReport.writeTables`, `SessionReport.writeTable` and the YAML directives
  they emit, `SessionReport.directives` (`SessionReport.Tables`).
- **L4YAML**: `L4YAML.Api`, the public root of the YAML library, comes with this import, so
  `L4YAML.parseAs`, `L4YAML.toYaml` and `L4YAML.Schema.Dump.dumpTyped` apply to the types above
  without a second import.

## What it leaves out

The umbrella module `SessionReport` imports this module and additionally brings what computes a
report: the collector output and its line formats (`SessionReport.Raw`), the builder
(`SessionReport.Build`), the project filter (`SessionReport.Filter`) and their time and string
helpers (`SessionReport.Time`, `SessionReport.Str`, the latter adding declarations to the
`String` namespace).  Import the umbrella to build or filter a report; import this module to read
or write one, and to document a consumer's API (doc-gen4 over this root generates pages for its
import closure only).

Neither root imports `SessionReport.Http` (the libcurl bindings of package `Curl`) or
`SessionReport.Main` (the `session-report` command line), so an executable built on either root
needs no libcurl to link or run.  Its build still compiles the C++ wrapper of package `Curl`: Lake
builds the `extern_lib` of every package this one requires, whatever the consumer imports.

`Tests/Guards/ApiRoot.lean` pins the modules of this package in the closure of this root, checks
that none of package `Curl` is among them, and checks that every name listed above resolves
through this import alone.
-/
