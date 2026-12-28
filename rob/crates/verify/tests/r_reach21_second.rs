//! Both second leads and the Unwon obstruction.
#[test]
fn second_receipt() {
    assert_eq!(
        rob_verify::reach21_second::receipt(),
        include_str!("../../../receipts/verify_reach21_second.txt")
    );
}
