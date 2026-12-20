use serde_json::Value;

pub const CORE_AETHER: &str = "aether";
pub const CORE_PSIPHON: &str = "psiphon";

#[derive(Debug, Clone, PartialEq, Eq)]
pub enum Notice {
    SocksPort(u16),
    Tunnels(u32),
    Region(String),
    RouteBypass(String),
    Failure(String),
    Info(String),
}

pub fn parse_notice(line: &str) -> Option<Notice> {
    let trimmed = line.trim();
    if !trimmed.starts_with('{') {
        return None;
    }

    let parsed: Value = serde_json::from_str(trimmed).ok()?;
    let kind = parsed.get("noticeType")?.as_str()?;
    let data = parsed.get("data");

    let field = |name: &str| -> Option<&Value> { data.and_then(|value| value.get(name)) };

    match kind {
        "ListeningSocksProxyPort" => field("port")
            .and_then(Value::as_u64)
            .map(|port| Notice::SocksPort(port as u16)),

        "Tunnels" => field("count")
            .and_then(Value::as_u64)
            .map(|count| Notice::Tunnels(count as u32)),

        "ConnectedServerRegion" => field("serverRegion")
            .and_then(Value::as_str)
            .map(|region| Notice::Region(region.to_string())),

        "ConnectedServer" => field("routeBypassIPAddress")
            .and_then(Value::as_str)
            .filter(|address| !address.is_empty())
            .map(|address| Notice::RouteBypass(address.to_string())),

        "EstablishTunnelTimeout" => Some(Notice::Failure(
            "psiphon could not establish a tunnel in time".to_string(),
        )),

        "SocksProxyPortInUse" => Some(Notice::Failure(format!(
            "the socks port {} is already in use",
            field("port").and_then(Value::as_u64).unwrap_or_default()
        ))),

        "HttpProxyPortInUse" => Some(Notice::Failure(format!(
            "the http proxy port {} is already in use",
            field("port").and_then(Value::as_u64).unwrap_or_default()
        ))),

        "Error" | "Alert" | "ServerAlert" => field("message")
            .and_then(Value::as_str)
            .map(|message| Notice::Failure(message.to_string())),

        "Info" | "Warning" => field("message")
            .and_then(Value::as_str)
            .map(|message| Notice::Info(message.to_string())),

        _ => None,
    }
}

pub fn describe(line: &str) -> Option<String> {
    match parse_notice(line)? {
        Notice::SocksPort(port) => Some(format!("[+] socks proxy listening on {port}")),
        Notice::Tunnels(count) if count > 0 => Some(format!("[+] {count} tunnel(s) established")),
        Notice::Tunnels(_) => Some("[!] no tunnels are established".to_string()),
        Notice::Region(region) => Some(format!("[+] connected through {region}")),
        Notice::RouteBypass(address) => {
            Some(format!("[+] server {address} must stay outside the tunnel"))
        }
        Notice::Failure(message) => Some(format!("[-] {message}")),
        Notice::Info(message) => Some(format!("[*] {message}")),
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn notices_are_read() {
        assert_eq!(
            parse_notice(r#"{"noticeType":"ListeningSocksProxyPort","data":{"port":1819}}"#),
            Some(Notice::SocksPort(1819))
        );
        assert_eq!(
            parse_notice(r#"{"noticeType":"Tunnels","data":{"count":1}}"#),
            Some(Notice::Tunnels(1))
        );
        assert_eq!(
            parse_notice(
                r#"{"noticeType":"ConnectedServer","data":{"routeBypassIPAddress":"1.2.3.4"}}"#
            ),
            Some(Notice::RouteBypass("1.2.3.4".to_string()))
        );
        assert_eq!(
            parse_notice(r#"{"noticeType":"ConnectedServer","data":{"region":"NL"}}"#),
            None
        );
        assert!(matches!(
            parse_notice(r#"{"noticeType":"EstablishTunnelTimeout","data":{}}"#),
            Some(Notice::Failure(_))
        ));
        assert_eq!(parse_notice("starting up"), None);
    }
}
