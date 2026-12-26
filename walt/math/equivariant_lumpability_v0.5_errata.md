# Errata to *Equivariant Controlled Lumpability over Declared Role Interfaces*, v0.5

**Status:** exploratory mathematical companion, the same tier as its parent.
**Date:** 2026-12-26
**Parent:** `walt/math/equivariant_lumpability_v0.5.md` (2026-08-10). The parent stays verbatim (DS-A18); where the
two differ, this companion governs (DS-A17).
**Provenance:** found on 2026-12-25 in a read-through of walt's mathematics, written up by an agent (Claude), and not
yet read by the parent's author. The matching ruling is ECL-A1..ECL-A4 in `walt/CENSUS-RULINGS.md`.
**Machine check:** `equivariant_lumpability_v0.5_errata.lean`, beside this file: the repaired theorem in general form,
and the example of §2 in the repository's own Lean game. `walt/ci/check.sh` compiles it on every run.

## In one paragraph

The parent's theorem lets a plan made on merged positions be carried back to the real game. That is right for a player
who sees all four hands. For a player who does not, conclusions 1, 2 and 7 need one more hypothesis: a renaming may
differ between two things the player can tell apart, but not between two deals that look the same to them. Without it
the merged value can be too large. No number in the record is known to depend on the slip.

## 1. Where the proof slips

An abstract action ā = [x, a] is played, at a position x, as the concrete tile that stands for it there. Which tile
that is depends on x, through the transport Θᴬ_xy. The proof says so in passing: "the action bijections select the
corresponding legal concrete action **at every representative** in the current descriptor fiber". Reading the
representative means reading the hidden hands.

So conclusion 2 calls a policy *lawful* that may lead one tile in deal x and another in deal y, when x and y look the
same to the player. Conclusion 7 then gives that policy's value as the value of the real game. Conclusion 1 slips with
them: "lead the 3:0" is one play to the player, but in x and in y it belongs to two different abstract actions, so no
abstract action filters the player's belief.

The parent's preamble has the missing words: two situations are the same when one policy produces the same outcome
"**given what the seat knows and does not know**". The definition that follows does not carry them.

## 2. Two deals, one merged position

Sixes are trump and all seven have been played. Two tricks are left. No tile below carries count.

| seat | deal x | deal y |
|---|---|---|
| focal, on lead | 3:0, 4:0 | 3:0, 4:0 |
| next | **4:4**, 1:1 | **3:3**, 1:1 |
| partner | **3:3**, 2:2 | **4:4**, 2:2 |
| third | 1:0, 2:1 | 1:0, 2:1 |

Renaming threes and fours turns x into y, and goes on doing so after every play that can follow. Let d be "the position
up to that renaming", with the renaming as its transport. Every condition of the parent's definition holds, for the
uniform-legal field and for any other field that treats renamed positions alike.

- In x, leading 3:0 takes both tricks and leading 4:0 takes none, whatever the other three play. In y it is the reverse.
- The merged game has one position and two actions. The good one means "lead the suit whose double partner holds". It
  takes both tricks, so **V_quot = 2**.
- With x and y equally likely, the player has two leads, and each is worth ½·2 + ½·0. So **V_exact = 1**.

The parent's ledger says, as a boundary, that the real optimum might not be attained inside the merged policy class.
That guards against a merged value that is too small. This one is too large: the class holds a policy nobody can follow.

The coarsest quotient of the census, r3, merges these two deals as well: they have the same signature.

## 3. The repaired theorem

Write x ~ y when the focal player cannot tell the positions apart: the same hand, and the same public record.

> **Hypothesis (NA), non-anticipative transports.** Whenever x ~ y and d(x) = d(y), the transport Θᴬ_xy is the identity
> on the player's own plays, and Θᵒᵇˢ_xy is the identity on what the player sees.

A **plan** is a function from what the player has seen to a legal play. The lawful policies are the plans and their
mixtures.

> **Theorem ECL, repaired.** Let the continuation be finite and graded, and let d be equivariantly strongly controlled-lumpable with
> transports that satisfy (NA).
>
> 1. If x ~ y and d(x) = d(y), then every plan gives the same joint law of (what is seen, Σᵢ kᵢ, d(xₙ)) from x as from y.
> 2. So at one information state, the value of a plan depends on the belief β only through d_#β. The same holds for the
>    best value over any set of plans, all lawful plans included.
> 3. The merged belief d_#β is updated by K̄ alone.
> 4. Suppose one renaming, the same for every position in information state I, carries I and its belief β onto J and γ,
>    now and after every play. Then it matches the plans at I with the plans at J, with the same laws and values.

**Proof.** (1) By induction on the number of plays left. With none left, the law is a point at d(x) = d(y). Otherwise
let the plan begin with the play a. By (ECL) and (NA), for every increment k, sight o and class z,

  Σ over x′ with d(x′) = z of K_a(x; k, o, x′)  =  Σ over y′ with d(y′) = z of K_a(y; k, o, y′),

with the same a and the same o on both sides. Two successors reached after the same a and o look the same to the
player, so by induction the rest of the plan has the same law from any two of them in one class. Multiply and sum.
(2) Average (1) over β; what remains is a sum over classes weighted by d_#β. The best value over a set of plans is a
maximum of equal numbers. (3) is (1) for one play, normalised on a sight of positive probability. (4) Rename every label
in the plan and apply (1) at J. ∎

In the Lean file, (1) is `expect_eq` and (2) is `expect_belief_eq`. They are stated for a merge that leaves all labels
alone; for a carrier with many information states, make the information state part of d, and (ECL) with (NA) becomes that
condition.

With (NA), and with "abstract policy" read as a plan, so that it names one play for the whole information state and not
one for each class in it, the parent's proof goes through as written and its seven conclusions hold for a seat.

## 4. What stands

- **The parent's theorem for a player who sees the deal.** Then x ~ y only if x = y, and (NA) says nothing. This is the
  theory of homomorphisms of Markov decision processes. Lemma V, on world-informed values, is this case.
- **v0.4 §12.6**, which compares plays and sights by their own names. (NA) holds by definition.
- **The pmake invariance lemma** (`WALT-MATH-RULING-2026-08-17-pmake-and-the-walk-to-trick-1.md`, Q2). Its renaming fixes
  the focal hand and moves a whole belief at once: part 4.
- **Lemma S and Lemma S-fold.** They carry one seat's situation, with its whole fiber, onto another's: part 4.
- **Every class count and every ECL receipt of the census.** They are statements about kernels, not about a seat's policy.
- **The values in the record.** The hidden-information solves that were looked at run on concrete information states. The
  one run that would have searched the merged graph for a seat, P-A14's re-solve, was never built.

## 5. What changes

- For a seat, conclusions 1, 2 and 7 carry (NA).
- **Ruling Y3** called a search of the live class graph with K̄ exact for a seat. It is exact for world-informed values,
  and for a seat only where (NA) holds. r3 matches plays by their place in a sorted order, so in general it does not hold.
- **Inside one information state, the literal comparison of v0.4 §12.6 is the right one for a seat.** The parent was
  written because that comparison merged almost nothing. Renaming does add merges. What (NA) licenses for a seat are
  merges between information states, as in Lemma S-fold, and not between the deals behind one of them.

## 6. The literature

The lossless abstractions known for games with hidden information carry this hypothesis. Gilpin and Sandholm (*Journal of
the ACM* 54(5), 2007, doi:10.1145/1284320.1284324) merge signals dealt by chance and never rename actions. Kroer and
Sandholm (*EC* 2016, doi:10.1145/2940716.2940736) merge whole information sets, and matched endings must follow the same
sequence of the player's own actions in the smaller game. So a renaming belongs to an information set, and the player can
see which one applies.
