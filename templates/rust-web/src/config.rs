use std::{env, net::SocketAddr};

use crate::error::{Error, Result};

/// settings read from the environment, `.cade` sets the dev defaults
#[derive(Debug, Clone)]
pub struct Config {
    pub addr: SocketAddr,
    pub app_name: String,
}

impl Config {
    pub fn from_env() -> Result<Self> {
        let addr = var_or("APP_ADDR", "127.0.0.1:3000");
        let addr = addr
            .parse()
            .map_err(|_| Error::Config(format!("APP_ADDR isn't host:port, got {addr:?}")))?;

        Ok(Self {
            addr,
            app_name: var_or("APP_NAME", env!("CARGO_PKG_NAME")),
        })
    }
}

fn var_or(key: &str, default: &str) -> String { env::var(key).unwrap_or_else(|_| default.to_owned()) }
