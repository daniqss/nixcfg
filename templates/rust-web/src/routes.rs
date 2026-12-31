use std::sync::atomic::Ordering;

use axum::{
    Json, Router,
    extract::{Path, State},
    routing::get,
};
use serde::Serialize;

use crate::{
    AppState,
    error::{Error, Result},
};

pub fn router() -> Router<AppState> {
    Router::new()
        .route("/health", get(health))
        .route("/api/hello/{name}", get(hello))
}

#[derive(Serialize)]
struct Health {
    status: &'static str,
    app: String,
    version: &'static str,
}

async fn health(State(state): State<AppState>) -> Json<Health> {
    Json(Health {
        status: "ok",
        app: state.config.app_name.clone(),
        version: env!("CARGO_PKG_VERSION"),
    })
}

#[derive(Serialize)]
struct Hello {
    message: String,
    greetings: u64,
}

async fn hello(State(state): State<AppState>, Path(name): Path<String>) -> Result<Json<Hello>> {
    if name.len() > 64 {
        return Err(Error::BadRequest("name is longer than 64 characters".into()));
    }

    let greetings = state.greetings.fetch_add(1, Ordering::Relaxed) + 1;
    Ok(Json(Hello {
        message: format!("hello, {name}!"),
        greetings,
    }))
}

#[cfg(test)]
mod tests {
    use axum::{
        body::{Body, to_bytes},
        http::{Request, StatusCode},
    };
    use serde_json::Value;
    use tower::ServiceExt;

    use crate::{AppState, app, config::Config};

    async fn get(uri: &str) -> (StatusCode, Value) {
        let config = Config {
            addr: "127.0.0.1:0".parse().unwrap(),
            app_name: "test".into(),
        };
        let response = app(AppState::new(config))
            .oneshot(Request::get(uri).body(Body::empty()).unwrap())
            .await
            .unwrap();

        let status = response.status();
        let body = to_bytes(response.into_body(), usize::MAX).await.unwrap();
        (status, serde_json::from_slice(&body).unwrap())
    }

    #[tokio::test]
    async fn health() {
        let (status, body) = get("/health").await;
        assert_eq!(status, StatusCode::OK);
        assert_eq!(body["status"], "ok");
        assert_eq!(body["app"], "test");
    }

    #[tokio::test]
    async fn hello() {
        let (status, body) = get("/api/hello/ferris").await;
        assert_eq!(status, StatusCode::OK);
        assert_eq!(body["message"], "hello, ferris!");
        assert_eq!(body["greetings"], 1);
    }

    #[tokio::test]
    async fn hello_rejects_long_names() {
        let (status, body) = get(&format!("/api/hello/{}", "a".repeat(65))).await;
        assert_eq!(status, StatusCode::BAD_REQUEST);
        assert!(body["error"].is_string());
    }
}
