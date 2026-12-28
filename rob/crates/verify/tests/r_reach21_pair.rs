//! Left and partner play.
#[test]
fn pair_receipt() {
    assert_eq!(
        rob_verify::reach21_pair::receipt(),
        include_str!("../../../receipts/verify_reach21_pair.txt")
    );
}
