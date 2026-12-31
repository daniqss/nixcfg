pub mod config;
pub mod error;
pub mod routes;

use std::sync::{Arc, atomic::AtomicU64};

use axum::Router;
use tower_http::trace::TraceLayer;

use crate::config::Config;

/// shared by every handler, put pools and clients here
#[derive(Clone)]
pub struct AppState {
    pub config: Arc<Config>,
    pub greetings: Arc<AtomicU64>,
}

impl AppState {
    pub fn new(config: Config) -> Self {
        Self {
            config: Arc::new(config),
            greetings: Arc::default(),
        }
    }
}

pub fn app(state: AppState) -> Router {
    routes::router()
        .layer(TraceLayer::new_for_http())
        .with_state(state)
}
