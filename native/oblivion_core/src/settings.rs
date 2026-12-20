use serde::{Deserialize, Serialize};

#[derive(Debug, Clone, Deserialize, Serialize)]
#[serde(rename_all = "camelCase")]
pub struct TunnelSettings {
    #[serde(default = "default_core")]
    pub core: String,
    #[serde(default)]
    pub psiphon: String,
    #[serde(default)]
    pub tor: String,
    #[serde(default = "default_protocol")]
    pub protocol: String,
    #[serde(default = "default_scan_mode")]
    pub scan_mode: String,
    #[serde(default = "default_obfuscation")]
    pub obfuscation: String,
    #[serde(default)]
    pub noize_profile: String,
    #[serde(default = "default_ip_version")]
    pub ip_version: String,
    #[serde(default = "default_log_level")]
    pub log_level: String,
    #[serde(default)]
    pub endpoint: String,
    #[serde(default = "default_socks_port")]
    pub socks_port: u16,
    #[serde(default)]
    pub allow_lan: bool,
    #[serde(default)]
    pub proxy_only: bool,
    #[serde(default)]
    pub system_proxy: bool,
    #[serde(default)]
    pub data_dir: String,
    #[serde(default = "default_true")]
    pub fast_first_connect: bool,
    #[serde(default = "default_tunnel_interface")]
    pub tunnel_interface: String,
    #[serde(default = "default_mtu")]
    pub tunnel_mtu: u16,
    #[serde(default)]
    pub core_mtu: u16,
    #[serde(default)]
    pub bypass_uid: Option<u32>,
    #[serde(default)]
    pub edge_endpoint: String,
    #[serde(default = "default_true")]
    pub override_dns: bool,
    #[serde(default)]
    pub dns_primary: String,
    #[serde(default)]
    pub dns_secondary: String,
    #[serde(default)]
    pub map_dns: bool,
    #[serde(default)]
    pub psiphon_server_entries: String,
    #[serde(default)]
    pub psiphon_tactics: String,
}

fn default_tunnel_interface() -> String {
    "oblivion0".to_string()
}

fn default_mtu() -> u16 {
    1500
}

pub const NOIZE_AUTO: &str = "auto";

pub const MAP_DNS_ADDRESS: &str = "198.18.0.2";
const MAP_DNS_NETWORK: &str = "198.18.128.0";
const MAP_DNS_NETMASK: &str = "255.255.128.0";

const TUN_MTU_MIN: u16 = 1280;
const TUN_MTU_MAX: u16 = 9000;
const CORE_MTU_MIN: u16 = 576;
const CORE_MTU_MAX: u16 = 1500;

fn default_core() -> String {
    crate::psiphon::CORE_AETHER.to_string()
}

fn legacy_places(core: &str) -> (&'static str, &'static str) {
    match core.trim().to_ascii_lowercase().as_str() {
        "psiphon" => ("only", "off"),
        "chain" => ("chain", "off"),
        "psiphon-reverse" => ("reverse", "off"),
        "tor" => ("off", "only"),
        "tor-chain" => ("off", "chain"),
        "tor-reverse" => ("off", "reverse"),
        _ => ("off", "off"),
    }
}

fn default_protocol() -> String {
    "masque".to_string()
}

fn default_scan_mode() -> String {
    "balanced".to_string()
}

fn default_obfuscation() -> String {
    "balanced".to_string()
}

fn default_ip_version() -> String {
    "both".to_string()
}

fn default_log_level() -> String {
    "info".to_string()
}

fn default_socks_port() -> u16 {
    1819
}

fn default_true() -> bool {
    true
}

#[derive(Debug, Clone, Deserialize)]
pub struct ConnectRequest {
    pub settings: TunnelSettings,
    #[serde(default)]
    pub arguments: Vec<String>,
}

impl TunnelSettings {
    fn psiphon_place(&self) -> &str {
        match self.psiphon.trim() {
            "" => legacy_places(&self.core).0,
            chosen => chosen,
        }
    }

    fn tor_place(&self) -> &str {
        match self.tor.trim() {
            "" => legacy_places(&self.core).1,
            chosen => chosen,
        }
    }

    pub fn uses_chain(&self) -> bool {
        self.psiphon_place().eq_ignore_ascii_case("chain")
    }

    pub fn psiphon_only(&self) -> bool {
        self.psiphon_place().eq_ignore_ascii_case("only")
    }

    pub fn psiphon_reverse(&self) -> bool {
        self.psiphon_place().eq_ignore_ascii_case("reverse")
    }

    pub fn tor_only(&self) -> bool {
        self.tor_place().eq_ignore_ascii_case("only")
    }

    pub fn tor_chain(&self) -> bool {
        self.tor_place().eq_ignore_ascii_case("chain")
    }

    pub fn tor_reverse(&self) -> bool {
        self.tor_place().eq_ignore_ascii_case("reverse")
    }

    pub fn uses_tor(&self) -> bool {
        self.tor_only() || self.tor_chain() || self.tor_reverse()
    }

    pub fn runs_alone(&self) -> bool {
        self.psiphon_only() || self.tor_only()
    }

    pub fn carries_inside(&self) -> bool {
        self.uses_chain() || self.tor_chain()
    }

    pub fn dials_through(&self) -> bool {
        self.psiphon_reverse() || self.tor_reverse()
    }

    pub fn runs_psiphon(&self) -> bool {
        self.psiphon_only() || self.uses_chain() || self.psiphon_reverse()
    }

    pub fn effective_protocol(&self) -> String {
        let chosen = self.protocol.trim();
        let needs_udp = chosen.eq_ignore_ascii_case("wg")
            || chosen.eq_ignore_ascii_case("wireguard")
            || chosen.eq_ignore_ascii_case("gool-classic");
        if self.dials_through() && needs_udp {
            "masque".to_string()
        } else {
            self.protocol.clone()
        }
    }

    pub fn uses_masque(&self) -> bool {
        let protocol = self.effective_protocol();
        let protocol = protocol.trim();
        protocol.eq_ignore_ascii_case("masque") || protocol.eq_ignore_ascii_case("mim")
    }

    pub fn core_name(&self) -> &'static str {
        crate::psiphon::CORE_AETHER
    }

    pub fn aether_socks_port(&self) -> u16 {
        if !self.carries_inside() {
            return self.socks_port;
        }
        match self.socks_port.checked_add(11) {
            Some(_) => self.socks_port + 10,
            None => self.socks_port.saturating_sub(10),
        }
    }

    pub fn bind_host(&self) -> &'static str {
        if self.allow_lan {
            "0.0.0.0"
        } else {
            "127.0.0.1"
        }
    }

    pub fn http_proxy_port(&self) -> u16 {
        self.socks_port.saturating_add(1)
    }

    pub fn noize(&self) -> String {
        let mapped = self.noize_profile.trim();
        if !mapped.is_empty() {
            return mapped.to_string();
        }
        self.obfuscation.clone()
    }

    pub fn noize_chosen(&self) -> bool {
        let noize = self.noize();
        let noize = noize.trim();
        !noize.is_empty() && !noize.eq_ignore_ascii_case(NOIZE_AUTO)
    }

    pub fn identity_path(&self) -> Option<String> {
        let base = self.data_dir.trim();
        if base.is_empty() {
            return None;
        }
        let separator = if base.ends_with(std::path::MAIN_SEPARATOR) {
            ""
        } else {
            std::path::MAIN_SEPARATOR_STR
        };
        Some(format!("{base}{separator}aether.toml"))
    }

    pub fn core_environment(&self) -> Vec<(String, String)> {
        let mut env = Vec::new();

        if let Some(path) = self.identity_path() {
            env.push(("AETHER_CONFIG".to_string(), path));
        }

        let data = self.data_dir.trim();
        if !data.is_empty() {
            env.push(("AETHER_PSIPHON_DIR".to_string(), format!("{data}/psiphon")));
        }

        let entries = self.psiphon_server_entries.trim();
        if !entries.is_empty() && std::path::Path::new(entries).is_file() {
            env.push((
                "AETHER_PSIPHON_SERVER_ENTRIES".to_string(),
                entries.to_string(),
            ));
        }

        if let Some((path, _)) = self.psiphon_overlay() {
            if std::path::Path::new(&path).is_file() {
                env.push(("AETHER_PSIPHON_CONFIG".to_string(), path));
            }
        }

        if self.uses_masque() {
            if let Some(mtu) = self.inner_mtu() {
                env.push(("AETHER_MASQUE_MTU".to_string(), mtu.to_string()));
            }
        }

        env
    }

    pub fn psiphon_overlay(&self) -> Option<(String, String)> {
        let disable = match self.psiphon_tactics.trim() {
            "off" => true,
            "on" => false,
            _ => return None,
        };
        let data = self.data_dir.trim();
        if data.is_empty() {
            return None;
        }
        Some((
            format!("{data}/psiphon-overlay.json"),
            format!("{{\"DisableTactics\":{disable}}}"),
        ))
    }

    pub fn dns_servers(&self) -> Vec<String> {
        let mut servers = Vec::new();
        for candidate in [&self.dns_primary, &self.dns_secondary] {
            let value = candidate.trim();
            if !value.is_empty() && !servers.iter().any(|entry| entry == value) {
                servers.push(value.to_string());
            }
        }
        if servers.is_empty() {
            servers.push("1.1.1.1".to_string());
            servers.push("1.0.0.1".to_string());
        }
        servers
    }

    pub fn device_dns_servers(&self) -> Vec<String> {
        if self.map_dns {
            vec![MAP_DNS_ADDRESS.to_string()]
        } else {
            self.dns_servers()
        }
    }

    pub fn redirects_dns(&self) -> bool {
        self.override_dns || self.map_dns
    }

    pub fn tun_mtu(&self) -> u16 {
        self.tunnel_mtu.clamp(TUN_MTU_MIN, TUN_MTU_MAX)
    }

    pub fn inner_mtu(&self) -> Option<u16> {
        (CORE_MTU_MIN..=CORE_MTU_MAX)
            .contains(&self.core_mtu)
            .then_some(self.core_mtu)
    }

    pub fn tunnel_mode(&self) -> bool {
        !self.proxy_only
    }

    pub fn system_proxy_mode(&self) -> bool {
        self.proxy_only && self.system_proxy
    }

    pub fn manual_gateway(&self) -> Option<String> {
        let value = self.endpoint.trim();
        let classic = self
            .effective_protocol()
            .trim()
            .eq_ignore_ascii_case("gool-classic");
        if value.is_empty() || classic {
            None
        } else {
            Some(value.to_string())
        }
    }

    pub fn log_directory(&self) -> std::path::PathBuf {
        let base = self.data_dir.trim();
        if base.is_empty() {
            std::env::temp_dir()
        } else {
            std::path::PathBuf::from(base)
        }
    }

    pub fn dual_stack(&self) -> bool {
        matches!(self.ip_version.trim(), "both" | "dual" | "v6")
    }

    pub fn hev_log_level(&self) -> &'static str {
        match self.log_level.as_str() {
            "trace" => "debug",
            "debug" => "info",
            _ => "warn",
        }
    }

    pub fn hev_config(&self, log_path: Option<&str>) -> String {
        let mut config = String::new();
        config.push_str("tunnel:\n");
        config.push_str(&format!("  name: '{}'\n", self.tunnel_interface));
        config.push_str(&format!("  mtu: {}\n", self.tun_mtu()));
        config.push_str("  ipv4: '198.18.0.1'\n");
        if self.dual_stack() {
            config.push_str("  ipv6: 'fc00::1'\n");
        }
        config.push_str("socks5:\n");
        config.push_str(&format!("  port: {}\n", self.socks_port));
        config.push_str("  address: '127.0.0.1'\n");
        config.push_str("  udp: 'udp'\n");
        if self.map_dns {
            config.push_str("mapdns:\n");
            config.push_str(&format!("  address: {MAP_DNS_ADDRESS}\n"));
            config.push_str("  port: 53\n");
            config.push_str(&format!("  network: {MAP_DNS_NETWORK}\n"));
            config.push_str(&format!("  netmask: {MAP_DNS_NETMASK}\n"));
            config.push_str("  cache-size: 10000\n");
        }
        config.push_str("misc:\n");
        config.push_str(&format!("  log-level: '{}'\n", self.hev_log_level()));
        if let Some(path) = log_path {
            config.push_str(&format!("  log-file: '{path}'\n"));
        }
        config.push_str("  limit-nofile: 65535\n");
        config
    }
}

pub fn edge_ip(raw: &str) -> Option<std::net::IpAddr> {
    let trimmed = raw.trim();
    if trimmed.is_empty() {
        return None;
    }

    if let Ok(address) = trimmed.parse::<std::net::SocketAddr>() {
        return Some(address.ip());
    }
    if let Ok(ip) = trimmed.parse::<std::net::IpAddr>() {
        return Some(ip);
    }

    if let Some(rest) = trimmed.strip_prefix('[') {
        if let Some((host, _)) = rest.split_once(']') {
            return host.parse::<std::net::IpAddr>().ok();
        }
    }

    if let Some((host, _)) = trimmed.rsplit_once(':') {
        if let Ok(ip) = host.parse::<std::net::IpAddr>() {
            return Some(ip);
        }
    }

    None
}

#[cfg(test)]
mod tests {
    use super::*;

    fn settings_from(json: &str) -> TunnelSettings {
        serde_json::from_str(json).expect("settings should parse")
    }

    fn value_of<'a>(env: &'a [(String, String)], key: &str) -> Option<&'a str> {
        env.iter()
            .find(|(name, _)| name == key)
            .map(|(_, value)| value.as_str())
    }

    #[test]
    fn psiphon_tactics_go_into_an_overlay_only_when_chosen() {
        let auto = settings_from(r#"{"dataDir":"/data"}"#);
        assert!(auto.psiphon_overlay().is_none());

        let off = settings_from(r#"{"dataDir":"/data","psiphonTactics":"off"}"#);
        assert_eq!(
            off.psiphon_overlay(),
            Some((
                "/data/psiphon-overlay.json".to_string(),
                r#"{"DisableTactics":true}"#.to_string()
            ))
        );

        let on = settings_from(r#"{"dataDir":"/data","psiphonTactics":"on"}"#);
        assert_eq!(
            on.psiphon_overlay().map(|(_, body)| body),
            Some(r#"{"DisableTactics":false}"#.to_string())
        );

        let nowhere = settings_from(r#"{"psiphonTactics":"on"}"#);
        assert!(nowhere.psiphon_overlay().is_none());
    }

    #[test]
    fn the_core_is_given_paths_only() {
        let env = settings_from(r#"{"dataDir":"/data","protocol":"wg"}"#).core_environment();
        let keys: Vec<&str> = env.iter().map(|(key, _)| key.as_str()).collect();
        assert_eq!(keys, vec!["AETHER_CONFIG", "AETHER_PSIPHON_DIR"]);
        assert_eq!(value_of(&env, "AETHER_PSIPHON_DIR"), Some("/data/psiphon"));
    }

    #[test]
    fn without_a_data_dir_nothing_is_set() {
        assert!(settings_from("{}").core_environment().is_empty());
    }

    #[test]
    fn the_bundled_server_list_travels_only_as_a_real_file() {
        let missing = settings_from(r#"{"psiphonServerEntries":"/no/such/file"}"#);
        assert_eq!(
            value_of(&missing.core_environment(), "AETHER_PSIPHON_SERVER_ENTRIES"),
            None
        );

        let file = std::env::temp_dir().join("oblivion-settings-entries-test");
        std::fs::write(&file, "entry").expect("a temp file");
        let present = settings_from(&format!(
            r#"{{"psiphonServerEntries":"{}"}}"#,
            file.display()
        ));
        assert_eq!(
            value_of(&present.core_environment(), "AETHER_PSIPHON_SERVER_ENTRIES"),
            Some(file.to_string_lossy().as_ref())
        );
        let _ = std::fs::remove_file(file);
    }

    #[test]
    fn a_measured_core_mtu_reaches_masque_alone() {
        let masque = settings_from(r#"{"tunnelMtu":1280,"coreMtu":1180}"#).core_environment();
        assert_eq!(value_of(&masque, "AETHER_MASQUE_MTU"), Some("1180"));

        let wireguard = settings_from(r#"{"protocol":"wg","coreMtu":1180}"#).core_environment();
        assert_eq!(value_of(&wireguard, "AETHER_MASQUE_MTU"), None);

        let unset = settings_from("{}").core_environment();
        assert_eq!(value_of(&unset, "AETHER_MASQUE_MTU"), None);
    }

    #[test]
    fn the_tun_mtu_is_held_to_its_range() {
        assert_eq!(settings_from("{}").tun_mtu(), 1500);
        assert_eq!(settings_from(r#"{"tunnelMtu":200}"#).tun_mtu(), 1280);
        assert_eq!(settings_from(r#"{"tunnelMtu":60000}"#).tun_mtu(), 9000);
        assert!(settings_from(r#"{"tunnelMtu":1400}"#)
            .hev_config(None)
            .contains("  mtu: 1400\n"));
    }

    #[test]
    fn chaining_moves_aether_aside_so_the_carrier_holds_the_public_port() {
        assert_eq!(settings_from("{}").aether_socks_port(), 1819);
        assert_eq!(
            settings_from(r#"{"psiphon":"chain"}"#).aether_socks_port(),
            1829
        );
        assert_eq!(
            settings_from(r#"{"tor":"chain"}"#).aether_socks_port(),
            1829
        );
        assert_eq!(
            settings_from(r#"{"psiphon":"reverse"}"#).aether_socks_port(),
            1819
        );
        assert_eq!(
            settings_from(r#"{"psiphon":"chain","socksPort":65530}"#).aether_socks_port(),
            65520
        );
    }

    #[test]
    fn a_core_from_before_reads_as_the_same_places() {
        let chain = settings_from(r#"{"core":"chain"}"#);
        assert!(chain.uses_chain());
        let tor = settings_from(r#"{"core":"tor-reverse"}"#);
        assert!(tor.tor_reverse());
        assert!(tor.dials_through());
        let newer = settings_from(r#"{"core":"chain","psiphon":"off","tor":"only"}"#);
        assert!(!newer.uses_chain());
        assert!(newer.tor_only());
        assert!(newer.runs_alone());
    }

    #[test]
    fn through_a_carrier_wireguard_runs_as_masque() {
        let around = settings_from(r#"{"tor":"reverse","protocol":"wg"}"#);
        assert_eq!(around.effective_protocol(), "masque");
        assert!(around.uses_masque());
        let classic = settings_from(r#"{"protocol":"gool-classic","endpoint":"1.2.3.4:2408"}"#);
        assert_eq!(classic.manual_gateway(), None);
        let masque = settings_from(r#"{"endpoint":" 162.159.198.1:443 "}"#);
        assert_eq!(
            masque.manual_gateway().as_deref(),
            Some("162.159.198.1:443")
        );
    }

    #[test]
    fn names_are_answered_on_the_device_when_a_carrier_serves_the_tunnel() {
        let plain = settings_from("{}");
        assert!(!plain.hev_config(None).contains("mapdns"));
        assert_eq!(plain.device_dns_servers(), vec!["1.1.1.1", "1.0.0.1"]);

        let mapped = settings_from(r#"{"mapDns":true,"overrideDns":false}"#);
        let config = mapped.hev_config(None);
        assert!(config.contains("mapdns:\n  address: 198.18.0.2\n  port: 53\n"));
        assert_eq!(mapped.device_dns_servers(), vec![MAP_DNS_ADDRESS]);
        assert!(mapped.redirects_dns());
    }

    #[test]
    fn the_dns_servers_skip_blanks_and_repeats() {
        let settings = settings_from(r#"{"dnsPrimary":" 9.9.9.9 ","dnsSecondary":"9.9.9.9"}"#);
        assert_eq!(settings.dns_servers(), vec!["9.9.9.9"]);
    }

    #[test]
    fn automatic_obfuscation_names_no_profile() {
        assert!(!settings_from(r#"{"obfuscation":"auto"}"#).noize_chosen());
        assert!(settings_from(r#"{"obfuscation":"gfw"}"#).noize_chosen());
        assert_eq!(
            settings_from(r#"{"obfuscation":"auto","noizeProfile":"off"}"#).noize(),
            "off"
        );
    }
}

#[cfg(test)]
mod edge_tests {
    use super::edge_ip;

    #[test]
    fn an_endpoint_with_a_port_gives_up_its_address() {
        assert_eq!(
            edge_ip("162.159.195.1:2408").map(|ip| ip.to_string()),
            Some("162.159.195.1".to_string())
        );
    }

    #[test]
    fn a_bare_address_is_accepted() {
        assert_eq!(
            edge_ip("162.159.195.1").map(|ip| ip.to_string()),
            Some("162.159.195.1".to_string())
        );
    }

    #[test]
    fn a_bracketed_ipv6_endpoint_is_read() {
        assert_eq!(
            edge_ip("[2606:4700:d0::a29f:c001]:2408").map(|ip| ip.to_string()),
            Some("2606:4700:d0::a29f:c001".to_string())
        );
    }

    #[test]
    fn a_bare_ipv6_address_is_accepted() {
        assert_eq!(
            edge_ip("2606:4700:d0::a29f:c001").map(|ip| ip.to_string()),
            Some("2606:4700:d0::a29f:c001".to_string())
        );
    }

    #[test]
    fn nothing_usable_gives_nothing() {
        for raw in ["", "   ", "not-an-address", "example.com:443"] {
            assert_eq!(edge_ip(raw), None, "{raw}");
        }
    }
}
