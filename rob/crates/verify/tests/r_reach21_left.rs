//! Left leads or answers.
#[test]
fn left_receipt() {
    assert_eq!(
        rob_verify::reach21_left::receipt(),
        include_str!("../../../receipts/verify_reach21_left.txt")
    );
}
