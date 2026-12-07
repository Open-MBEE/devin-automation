import Lake
open Lake DSL

-- The library.  The `session-report` command line, which requires leanCurl, is the package in `cli/`.
package «devin-automation» where
  leanOptions := #[⟨`autoImplicit, false⟩]

require L4YAML from git
  "https://github.com/nasa-jpl/L4YAML.git" @ "352f1626c7442142c461a8c42a890239b8f1cb48"

@[default_target]
lean_lib SessionReport where
  requiresModuleSystem := true

-- Compile-time guards; a default target, so `lake build` runs them.
@[default_target]
lean_lib Tests where
  roots := #[`Tests.Guards.ApiRoot]
  requiresModuleSystem := true

-- `same-tables EXPECTED ACTUAL`: two reports decode to the same tables (the release smoke test).
@[default_target]
lean_exe «same-tables» where
  root := `Tests.SameTables
