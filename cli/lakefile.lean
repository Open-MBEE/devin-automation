import Lake
open Lake DSL

/-!
The `session-report` command line.  It is its own package so that the library package at the
root of this repository does not require leanCurl: a package that requires the library builds
none of it.
-/

package «session-report-cli» where
  leanOptions := #[⟨`autoImplicit, false⟩]
  -- One checkout and one build of each dependency for the root package and this one.
  packagesDir := "../.lake/packages"

require «devin-automation» from ".."

-- libcurl bindings for the collector (`session-report collect` calls the Devin REST API).
-- Upstream carries the `module` headers this package's `requiresModuleSystem` needs.
require Curl from git
  "https://github.com/bergmannjg/leanCurl.git" @ "a4954832a97d3d554278cd055aa7578c8af64823"

/-- leanCurl's `extern_lib` wraps libcurl but does not link it; the system library is linked here
by full path (`-K libcurl=<path>` overrides). -/
def libcurlSharedLib : String :=
  (get_config? libcurl).getD "/usr/lib/x86_64-linux-gnu/libcurl.so.4"

lean_lib SessionReportCli where
  requiresModuleSystem := true

@[default_target]
lean_exe «session-report» where
  root := `SessionReportCli.Main
  moreLinkArgs := #[libcurlSharedLib]
