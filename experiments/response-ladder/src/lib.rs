//! Experimental finite-bundle anytime best response. Not the production player.
pub mod mechanics;
pub mod core;
pub mod policy;
pub mod rollout;
#[cfg(feature = "gpu")]
pub mod gpu;
pub mod model;
pub mod player;

#[cfg(feature = "gpu")]
pub mod gpu_epochs;
