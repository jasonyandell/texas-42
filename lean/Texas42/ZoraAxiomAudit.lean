/-
Copyright (c) 2026 Jason Yandell. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Jason Yandell
-/
import Texas42.ZoraInstance

/-!
# Texas 42 / Zora bridge axiom receipt

This receipt has declaration-count parity with `Texas42.ZoraInstance`: the
bridge exports twelve source-level theorem declarations, and all twelve are
audited below.  Definitions, structures, abbreviations, and generated
recursors are intentionally outside the theorem receipt.
-/

-- `Texas42.FinPMF`: 3 / 3 public theorems.
#print axioms Texas42.FinPMF.toZoraWeight_mass
#print axioms Texas42.FinPMF.toZoraWeight_total
#print axioms Texas42.FinPMF.toZoraWeight_isProb

-- `Texas42.ZoraInstance`: 9 / 9 public theorems.
#print axioms Texas42.ZoraInstance.scoreThreshold_eq_make
#print axioms Texas42.ZoraInstance.signedGap_eq_finPMF_exp_sub
#print axioms Texas42.ZoraInstance.pivotal_eq_existing_pairwise
#print axioms Texas42.ZoraInstance.weight_eq_finPMF
#print axioms Texas42.ZoraInstance.weight_isProb
#print axioms Texas42.ZoraInstance.weightedValue_eq_exp
#print axioms Texas42.ZoraInstance.fixedValue_eq
#print axioms Texas42.ZoraInstance.bestResponse_latent_eq
#print axioms Texas42.ZoraInstance.bestResponse_eq
