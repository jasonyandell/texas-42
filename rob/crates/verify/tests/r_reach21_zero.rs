//! Opening slice and no-void binomial controls.
#[test]
fn opening_receipt() {
    let actual = rob_verify::reach21_zero::receipt();
    assert_eq!(
        actual,
        include_str!("../../../receipts/verify_reach21_zero.txt")
    );
    for row in [
        "[7, 7, 7] 1184040",
        "[7, 6, 7] 3108105",
        "[7, 7, 6] 3108105",
    ] {
        assert!(actual.lines().any(|line| line == row));
    }
}
