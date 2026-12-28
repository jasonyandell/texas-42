//! Regression checks for the independent REACH-21 six-completed-trick endgame
//! slice and terminal singleton verifier.

use rob_core::{
    compile_total_support, domino_id, reduce, AbstractCells, Domino, DominoId, Pip,
    TotalSupportNormalForm,
};
use rob_verify::reach21_six::{
    check_profile_partition, is_outer_decodable, run_six_trick_census, verify_profile,
    verify_single_pool, TERMINAL_PROFILE,
};

fn dom(h: u8, l: u8) -> DominoId {
    domino_id(Domino::new(
        Pip::new(h).expect("pip"),
        Pip::new(l).expect("pip"),
    ))
}

#[test]
fn six_trick_profile_partition_matches_reach04() {
    check_profile_partition();
}

#[test]
fn terminal_singleton_certified_reachable() {
    let t = verify_profile(TERMINAL_PROFILE);
    assert_eq!(t.pools, 1);
    assert_eq!(t.outer_decodable, 1);
    assert_eq!(t.certified_reachable, 1);
    assert_eq!(t.unresolved, 0);
}

#[test]
fn three_tile_feasible_but_unreachable_witness_rejected() {
    // Pool {2:1, 3:1, 3:2} at capacities (1, 1, 1): excluding 2:1 from seat 0,
    // 3:1 from seat 1, and 3:2 from seat 2 is Hall-feasible, already reduced,
    // and well-formed, yet no single declaration can separate all three tiles
    // simultaneously.
    let pool = [dom(2, 1), dom(3, 1), dom(3, 2)];
    let possible = [
        vec![false, true, true],
        vec![true, false, true],
        vec![true, true, false],
    ];
    let cells = AbstractCells::new(3, possible, [1, 1, 1]).expect("valid cells");
    assert!(cells.is_feasible());
    assert_eq!(reduce(&cells), cells);
    let TotalSupportNormalForm::Feasible(nf) = compile_total_support(&cells, None) else {
        panic!("witness is feasible");
    };
    assert!(nf.well_formed());
    assert!(
        !is_outer_decodable([1, 1, 1], &pool, &nf),
        "no declaration decodes this feasible (1,1,1) support"
    );

    // On this pool, strictly fewer than all 49 well-formed supports are reachable,
    // and every outer-decodable support is certified reachable.
    let (outer, certified, unresolved) = verify_single_pool([1, 1, 1], &pool);
    assert!(outer < 49);
    assert_eq!(outer, certified);
    assert_eq!(unresolved, 0);
}

#[test]
fn r_reach21_six_trick_exact_census() {
    let census = run_six_trick_census();
    let expected: [([usize; 3], u64, u64); 7] = [
        ([1, 1, 1], 3_276, 156_285),
        ([0, 1, 1], 378, 1_134),
        ([1, 0, 1], 378, 1_134),
        ([1, 1, 0], 378, 1_134),
        ([1, 0, 0], 28, 28),
        ([0, 1, 0], 28, 28),
        ([0, 0, 1], 28, 28),
    ];
    assert_eq!(census.six_trick_profiles.len(), expected.len());
    for (got, (cap, pools, count)) in census.six_trick_profiles.iter().zip(expected) {
        assert_eq!(got.capacities, cap);
        assert_eq!(got.pools, pools);
        assert_eq!(got.outer_decodable, count);
        assert_eq!(got.certified_reachable, count);
        assert_eq!(got.unresolved, 0);
    }
    assert_eq!(census.six_trick_outer_total, 159_771);
    assert_eq!(census.six_trick_reachable_total, 159_771);
    assert_eq!(census.six_trick_unresolved_total, 0);

    assert_eq!(census.terminal.capacities, [0, 0, 0]);
    assert_eq!(census.terminal.pools, 1);
    assert_eq!(census.terminal.outer_decodable, 1);
    assert_eq!(census.terminal.certified_reachable, 1);
    assert_eq!(census.terminal.unresolved, 0);
}
