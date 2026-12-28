import Lean

open Lean in
run_cmd do
  let env ← getEnv
  let mut count := 0
  for mod in env.header.moduleNames, data in env.header.moduleData do
    if Name.isPrefixOf `Texas42 mod || Name.isPrefixOf `Zora mod then
      for decl in data.constants do
        if let .thmInfo thm := decl then
          count := count + 1
          for ax in ← collectAxioms thm.name do
            unless #[`propext, `Classical.choice, `Quot.sound].contains ax do
              throwError "{thm.name} depends on forbidden axiom {ax}"
  if count == 0 then throwError "No project theorems found"
  IO.println s!"Audited {count} theorems in Texas42 and Zora"
