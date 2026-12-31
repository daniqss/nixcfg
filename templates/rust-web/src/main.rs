use rust_web::{AppState, app, config::Config, error::Result};
use tokio::{net::TcpListener, signal};
use tracing_subscriber::EnvFilter;

#[tokio::main]
async fn main() -> Result<()> {
    // RUST_LOG picks the level, e.g. RUST_LOG=rust_web=debug,tower_http=debug
    tracing_subscriber::fmt()
        .with_env_filter(EnvFilter::try_from_default_env().unwrap_or_else(|_| "info".into()))
        .init();

    let config = Config::from_env()?;
    let listener = TcpListener::bind(config.addr).await?;
    tracing::info!("listening on http://{}", listener.local_addr()?);

    axum::serve(listener, app(AppState::new(config)))
        .with_graceful_shutdown(shutdown())
        .await?;

    Ok(())
}

/// resolves on ctrl-c or SIGTERM, so in flight requests finish before exiting
async fn shutdown() {
    let ctrl_c = async {
        signal::ctrl_c().await.expect("can't listen for ctrl-c");
    };
    let terminate = async {
        signal::unix::signal(signal::unix::SignalKind::terminate())
            .expect("can't listen for SIGTERM")
            .recv()
            .await;
    };

    tokio::select! {
        () = ctrl_c => {},
        _ = terminate => {},
    }
    tracing::info!("shutting down");
}
