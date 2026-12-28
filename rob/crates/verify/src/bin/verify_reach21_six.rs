//! Independent REACH-21 verifier for the six-completed-trick endgame slice
//! (`max k == 1`, seven profiles) and the terminal singleton (`(0, 0, 0)`).

fn main() {
    print!("{}", rob_verify::reach21_six::receipt());
}
