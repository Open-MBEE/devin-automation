import Lake
open Lake DSL

package «devin-automation» where
  leanOptions := #[⟨`autoImplicit, false⟩]

require L4YAML from git
  "https://github.com/nasa-jpl/L4YAML.git" @ "352f1626c7442142c461a8c42a890239b8f1cb48"

-- libcurl bindings for the collector (`session-report collect` calls the Devin REST API).
-- Upstream carries the `module` headers this package's `requiresModuleSystem` needs.
require Curl from git
  "https://github.com/bergmannjg/leanCurl.git" @ "a4954832a97d3d554278cd055aa7578c8af64823"

/-- leanCurl's `extern_lib` wraps libcurl but does not link it; the system library is linked here
by full path (`-K libcurl=<path>` overrides). -/
def libcurlSharedLib : String :=
  (get_config? libcurl).getD "/usr/lib/x86_64-linux-gnu/libcurl.so.4"

@[default_target]
lean_lib SessionReport where
  requiresModuleSystem := true

@[default_target]
lean_exe «session-report» where
  root := `SessionReport.Main
  moreLinkArgs := #[libcurlSharedLib]

-- Compile-time guards; a default target, so `lake build` runs them.
@[default_target]
lean_lib Tests where
  roots := #[`Tests.Guards.ApiRoot]
  requiresModuleSystem := true

-- `same-tables EXPECTED ACTUAL`: two reports decode to the same tables (the release smoke test).
@[default_target]
lean_exe «same-tables» where
  root := `Tests.SameTables
