//! All labelled pools at trick closure, including both unreachable controls.
#[test]
fn first_receipt() {
    assert_eq!(
        rob_verify::reach21_zero::first_receipt(),
        include_str!("../../../receipts/verify_reach21_first.txt")
    );
}
