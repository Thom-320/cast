import config
import envoy

type SavedConfigEnv {
  SavedConfigEnv(
    server_host: Result(String, Nil),
    server_port: Result(String, Nil),
    websocket_url: Result(String, Nil),
    public_url: Result(String, Nil),
  )
}

fn snapshot_config_env() -> SavedConfigEnv {
  SavedConfigEnv(
    server_host: envoy.get("SERVER_HOST"),
    server_port: envoy.get("SERVER_PORT"),
    websocket_url: envoy.get("WEBSOCKET_URL"),
    public_url: envoy.get("PUBLIC_URL"),
  )
}

fn clear_config_env() -> Nil {
  envoy.unset("SERVER_HOST")
  envoy.unset("SERVER_PORT")
  envoy.unset("WEBSOCKET_URL")
  envoy.unset("PUBLIC_URL")
}

fn restore_var(name: String, value: Result(String, Nil)) -> Nil {
  case value {
    Ok(v) -> envoy.set(name, v)
    Error(Nil) -> envoy.unset(name)
  }
}

fn restore_config_env(saved: SavedConfigEnv) -> Nil {
  restore_var("SERVER_HOST", saved.server_host)
  restore_var("SERVER_PORT", saved.server_port)
  restore_var("WEBSOCKET_URL", saved.websocket_url)
  restore_var("PUBLIC_URL", saved.public_url)
}

pub fn get_config_reads_environment_and_defaults_test() {
  let saved = snapshot_config_env()
  clear_config_env()

  let defaults = config.get_config()

  envoy.set("SERVER_HOST", " 127.0.0.1 ")
  envoy.set("SERVER_PORT", " 1234 ")
  envoy.set("WEBSOCKET_URL", " wss://example.test/ws/ ")
  envoy.set("PUBLIC_URL", "https://example.test/")
  let configured = config.get_config()

  envoy.set("SERVER_PORT", "not-a-number")
  envoy.set("PUBLIC_URL", "https://example.test///")
  let invalid_port_and_slashes = config.get_config()

  envoy.set("SERVER_HOST", "   ")
  envoy.set("SERVER_PORT", "   ")
  envoy.set("WEBSOCKET_URL", "   ")
  envoy.set("PUBLIC_URL", "   ")
  let blank_values = config.get_config()

  restore_config_env(saved)

  assert defaults.server_host == "0.0.0.0"
  assert defaults.server_port == 6767
  assert defaults.websocket_url == ""
  assert defaults.public_url == ""

  assert configured.server_host == "127.0.0.1"
  assert configured.server_port == 1234
  assert configured.websocket_url == "wss://example.test/ws/"
  assert configured.public_url == "https://example.test"

  assert invalid_port_and_slashes.server_port == 6767
  assert invalid_port_and_slashes.public_url == "https://example.test//"

  assert blank_values.server_host == "0.0.0.0"
  assert blank_values.server_port == 6767
  assert blank_values.websocket_url == ""
  assert blank_values.public_url == ""
}
