use std::fs::{File, OpenOptions};
use std::io::{BufRead, BufReader, Read, Seek, SeekFrom, Write};
use std::path::{Path, PathBuf};
use std::process::{Child, Command, Stdio};
use std::sync::atomic::{AtomicBool, AtomicU64, Ordering};
use std::sync::mpsc::{channel, Receiver, Sender};
use std::sync::{Arc, Mutex};
use std::thread;
use std::time::{Duration, Instant, SystemTime, UNIX_EPOCH};

use crate::dns::DnsOverride;
use crate::helper;
use crate::net;
use crate::probe;
use crate::psiphon;
use crate::settings::TunnelSettings;
use crate::sysproxy::SystemProxy;
use crate::tunnel::TunnelDevice;

const UNAVAILABLE: &str = "unavailable";

const HELPER_READY_TIMEOUT: Duration = Duration::from_secs(120);

fn run_version(binary: &Path, flag: &str) -> Option<String> {
    let output = Command::new(binary).arg(flag).output().ok()?;
    let text = String::from_utf8(output.stdout).ok()?;
    let trimmed = text.trim().to_string();
    if trimmed.is_empty() {
        None
    } else {
        Some(trimmed)
    }
}

fn summarise_psiphon_version(output: &str) -> String {
    let field = |wanted: &str| {
        output.lines().find_map(|line| {
            let (name, value) = line.split_once(':')?;
            if name.trim() != wanted {
                return None;
            }
            let value = value.trim();
            (!value.is_empty()).then(|| value.to_string())
        })
    };

    match field("Revision") {
        Some(revision) => format!("psiphon {revision}"),
        None => "psiphon".to_string(),
    }
}
const HELPER_STOP_TIMEOUT: Duration = Duration::from_secs(10);

const POST_SCAN_HEADROOM: Duration = Duration::from_secs(60);

fn validation_budget(scan_mode: &str) -> Duration {
    let scan_budget = match scan_mode.trim().to_lowercase().as_str() {
        "turbo" | "fast" => Duration::from_secs(45),
        "thorough" | "deep" | "pro" => Duration::from_secs(300),
        "stealth" | "quiet" => Duration::from_secs(180),
        "ironclad" | "real" | "verify" | "guaranteed" => Duration::from_secs(180),
        _ => Duration::from_secs(120),
    };
    scan_budget + POST_SCAN_HEADROOM
}
const FAST_ATTEMPT_BUDGET: Duration = Duration::from_secs(30);

#[derive(Debug, Clone)]
struct Attempt {
    label: &'static str,
    noize: String,
    scan: String,
    budget: Duration,
}

fn carrier_budget(settings: &TunnelSettings) -> Duration {
    if settings.tor_only() || settings.tor_reverse() {
        CHAIN_TOR_BUDGET
    } else if settings.psiphon_reverse() {
        CHAIN_PSIPHON_BUDGET
    } else {
        Duration::ZERO
    }
}

fn chain_source(settings: &TunnelSettings) -> &'static str {
    if settings.tor_chain() {
        "tor"
    } else {
        psiphon::CORE_PSIPHON
    }
}

fn utc_stamp(now: SystemTime) -> String {
    let elapsed = now.duration_since(UNIX_EPOCH).unwrap_or_default();
    let seconds = elapsed.as_secs() as i64;
    let millis = elapsed.subsec_millis();
    let days = seconds.div_euclid(86_400);
    let of_day = seconds.rem_euclid(86_400);
    let shifted = days + 719_468;
    let era = shifted.div_euclid(146_097);
    let of_era = shifted.rem_euclid(146_097);
    let year_of_era = (of_era - of_era / 1460 + of_era / 36_524 - of_era / 146_096) / 365;
    let day_of_year = of_era - (365 * year_of_era + year_of_era / 4 - year_of_era / 100);
    let month_index = (5 * day_of_year + 2) / 153;
    let day = day_of_year - (153 * month_index + 2) / 5 + 1;
    let month = if month_index < 10 {
        month_index + 3
    } else {
        month_index - 9
    };
    let year = year_of_era + era * 400 + i64::from(month <= 2);
    format!(
        "{year:04}-{month:02}-{day:02}T{:02}:{:02}:{:02}.{millis:03}Z",
        of_day / 3600,
        of_day % 3600 / 60,
        of_day % 60
    )
}

fn attempt_ladder(settings: &TunnelSettings, arguments: &[String]) -> Vec<Attempt> {
    let configured = Attempt {
        label: "configured",
        noize: settings.noize(),
        scan: settings.scan_mode.clone(),
        budget: validation_budget(&settings.scan_mode) + carrier_budget(settings),
    };

    if settings.runs_alone() || settings.dials_through() || !settings.fast_first_connect {
        return vec![configured];
    }
    if arguments.iter().any(|argument| argument == "--team") {
        return vec![configured];
    }

    let fast = Attempt {
        label: "fast",
        noize: "off".to_string(),
        scan: "turbo".to_string(),
        budget: FAST_ATTEMPT_BUDGET,
    };

    if fast.noize == configured.noize && fast.scan == configured.scan {
        return vec![configured];
    }

    vec![fast, configured]
}

fn stage_attempt(
    settings: &TunnelSettings,
    arguments: &[String],
    attempt: &Attempt,
) -> (TunnelSettings, Vec<String>) {
    let mut staged = settings.clone();
    staged.obfuscation = attempt.noize.clone();
    staged.noize_profile = attempt.noize.clone();
    staged.scan_mode = attempt.scan.clone();

    let mut staged_arguments = arguments.to_vec();
    if staged.noize_chosen() {
        override_flag(&mut staged_arguments, "--noize", &attempt.noize);
    } else {
        remove_flag(&mut staged_arguments, "--noize");
    }
    override_flag(&mut staged_arguments, "--scan", &attempt.scan);

    (staged, staged_arguments)
}

fn remove_flag(arguments: &mut Vec<String>, flag: &str) {
    while let Some(position) = arguments.iter().position(|entry| entry == flag) {
        let end = (position + 2).min(arguments.len());
        arguments.drain(position..end);
    }
}

fn override_flag(arguments: &mut Vec<String>, flag: &str, value: &str) {
    if let Some(position) = arguments.iter().position(|entry| entry == flag) {
        if position + 1 < arguments.len() {
            arguments[position + 1] = value.to_string();
            return;
        }
    }
    arguments.push(flag.to_string());
    arguments.push(value.to_string());
}

const VALIDATION_INTERVAL: Duration = Duration::from_secs(1);
const CORE_WATCH_INTERVAL: Duration = Duration::from_secs(1);
const RECOVERY_INTERVAL: Duration = Duration::from_secs(2);
const LOGIN_CODE_WAIT: Duration = Duration::from_secs(300);
const CHAIN_PSIPHON_BUDGET: Duration = Duration::from_secs(180);
const CHAIN_TOR_BUDGET: Duration = Duration::from_secs(300);
const RETAINED_LOG_LINES: usize = 2500;
const MAX_TAILED_LOG_BYTES: u64 = 2 * 1024 * 1024;

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Stage {
    Disconnected,
    Connecting,
    Validating,
    Reconnecting,
    Connected,
    Disconnecting,
    Failed,
}

impl Stage {
    pub fn wire(self) -> &'static str {
        match self {
            Stage::Disconnected => "disconnected",
            Stage::Connecting => "connecting",
            Stage::Validating => "validating",
            Stage::Reconnecting => "reconnecting",
            Stage::Connected => "connected",
            Stage::Disconnecting => "disconnecting",
            Stage::Failed => "failed",
        }
    }
}

#[derive(Debug, Clone)]
pub struct Snapshot {
    pub stage: Stage,
    pub gateway: Option<String>,
    pub connected_at_millis: u64,
    pub message: Option<String>,
    pub tunnel_mode: bool,
}

impl Snapshot {
    pub fn disconnected() -> Self {
        Self {
            stage: Stage::Disconnected,
            gateway: None,
            connected_at_millis: 0,
            message: None,
            tunnel_mode: false,
        }
    }
}

fn hev_log_path(settings: &TunnelSettings) -> PathBuf {
    let directory = settings.log_directory();
    let _ = std::fs::create_dir_all(&directory);
    directory.join("oblivion-hevtun.log")
}

fn gateway_from_log(line: &str) -> Option<String> {
    const MARKERS: [&str; 7] = [
        "using forced peer ",
        "using cloudflare edge ",
        "selected MASQUE gateway ",
        "selected WireGuard endpoint ",
        "the assigned endpoint ",
        "cached gateway ",
        "cached endpoint ",
    ];

    if !line.contains("[+] ") {
        return None;
    }

    for marker in MARKERS {
        if let Some(index) = line.find(marker) {
            let rest = &line[index + marker.len()..];
            let candidate = rest
                .split_whitespace()
                .next()?
                .trim_end_matches([',', ';', '.']);
            if candidate.contains(':') && candidate.chars().any(|c| c.is_ascii_digit()) {
                return Some(candidate.to_string());
            }
        }
    }
    None
}

fn drops_tunnel(line: &str) -> bool {
    if line.contains("tunnel considered dead") {
        return true;
    }
    match line.find("[-]") {
        Some(at) => line[at..]
            .split(|c: char| !c.is_ascii_alphanumeric())
            .any(|word| word == "reconnecting"),
        None => false,
    }
}

fn problem_of(line: &str) -> Option<String> {
    let detail = line.trim().strip_prefix("Error:")?.trim();
    let inner = detail
        .split_once('(')
        .filter(|(kind, _)| !kind.is_empty() && kind.chars().all(|c| c.is_ascii_alphabetic()))
        .and_then(|(_, rest)| rest.strip_prefix('"'))
        .and_then(|rest| rest.strip_suffix("\")"))
        .map(|inner| inner.replace("\\\"", "\""))
        .unwrap_or_else(|| detail.to_string());
    let inner = inner.trim();
    (!inner.is_empty()).then(|| inner.to_string())
}

fn escape(value: &str) -> String {
    let mut out = String::with_capacity(value.len() + 8);
    for character in value.chars() {
        match character {
            '"' => out.push_str("\\\""),
            '\\' => out.push_str("\\\\"),
            '\n' => out.push_str("\\n"),
            '\r' => out.push_str("\\r"),
            '\t' => out.push_str("\\t"),
            '\u{08}' => out.push_str("\\b"),
            '\u{0c}' => out.push_str("\\f"),
            c if (c as u32) < 0x20 => {
                out.push_str(&format!("\\u{:04x}", c as u32));
            }
            c => out.push(c),
        }
    }
    out
}

pub struct Supervisor {
    core: Mutex<Option<Child>>,
    core_tree: Mutex<Option<crate::tree::Tree>>,
    core_problem: Mutex<Option<String>>,
    core_input: Mutex<Option<std::process::ChildStdin>>,
    snapshot: Mutex<Snapshot>,
    logs: Mutex<Vec<String>>,
    log_tx: Sender<String>,
    log_rx: Mutex<Receiver<String>>,
    shutting_down: Arc<AtomicBool>,
    session: AtomicU64,
    core_binary: Mutex<Option<PathBuf>>,
    psiphon_binary: Mutex<Option<PathBuf>>,
    device: TunnelDevice,
    helper: Mutex<Option<net::ElevatedProcess>>,
    helper_state: Mutex<Option<helper::Paths>>,
    active: Mutex<Option<TunnelSettings>>,
    resolver: Mutex<DnsOverride>,
    proxy: Mutex<SystemProxy>,
    observed_gateway: Mutex<Option<String>>,
    tunnel_count: Mutex<u32>,
    tunnel_dropped: AtomicBool,
    code_wait_until: Mutex<Option<Instant>>,
}

impl Supervisor {
    pub fn new() -> Self {
        let (log_tx, log_rx) = channel();
        Self {
            core: Mutex::new(None),
            core_tree: Mutex::new(None),
            core_problem: Mutex::new(None),
            core_input: Mutex::new(None),
            snapshot: Mutex::new(Snapshot::disconnected()),
            logs: Mutex::new(Vec::new()),
            log_tx,
            log_rx: Mutex::new(log_rx),
            shutting_down: Arc::new(AtomicBool::new(false)),
            session: AtomicU64::new(0),
            core_binary: Mutex::new(None),
            psiphon_binary: Mutex::new(None),
            device: TunnelDevice::new(),
            helper: Mutex::new(None),
            helper_state: Mutex::new(None),
            active: Mutex::new(None),
            resolver: Mutex::new(DnsOverride::new()),
            proxy: Mutex::new(SystemProxy::new()),
            observed_gateway: Mutex::new(None),
            tunnel_count: Mutex::new(0),
            tunnel_dropped: AtomicBool::new(false),
            code_wait_until: Mutex::new(None),
        }
    }

    pub fn submit_line(&self, line: &str) -> bool {
        use std::io::Write;

        let trimmed = line.trim();
        if trimmed.is_empty() {
            return false;
        }

        let mut guard = self.core_input.lock().unwrap();
        let Some(input) = guard.as_mut() else {
            return false;
        };

        match writeln!(input, "{trimmed}").and_then(|()| input.flush()) {
            Ok(()) => true,
            Err(error) => {
                self.log_from(
                    self.active_core(),
                    format!("[-] could not reach the core: {error}"),
                );
                false
            }
        }
    }

    pub fn recover_previous_session(&self) {
        if !net::is_privileged() {
            return;
        }
        if crate::dns::recover_stale_override() {
            self.log_from(
                self.active_core(),
                "[!] restored a resolver left behind by an earlier run",
            );
        }
        if net::tunnel_default_installed() {
            net::revert_tunnel_routes(true);
            self.log_from(
                self.active_core(),
                "[!] cleared routes left behind by an earlier run",
            );
        }
    }

    pub fn set_core_binary(&self, path: PathBuf) {
        *self.core_binary.lock().unwrap() = Some(path);
    }

    pub fn set_psiphon_binary(&self, path: PathBuf) {
        *self.psiphon_binary.lock().unwrap() = Some(path);
    }

    fn active_core(&self) -> &'static str {
        self.active
            .lock()
            .unwrap()
            .as_ref()
            .map(TunnelSettings::core_name)
            .unwrap_or(psiphon::CORE_AETHER)
    }

    fn binary_for(&self, _settings: &TunnelSettings) -> Option<PathBuf> {
        self.core_binary.lock().unwrap().clone()
    }

    pub fn snapshot_json(&self) -> String {
        let snapshot = self.snapshot.lock().unwrap().clone();
        let counters = self
            .helper_counters()
            .unwrap_or_else(|| self.device.counters());

        let gateway = snapshot
            .gateway
            .as_ref()
            .map(|value| format!("\"{}\"", escape(value)))
            .unwrap_or_else(|| "null".to_string());
        let message = snapshot
            .message
            .as_ref()
            .map(|value| format!("\"{}\"", escape(value)))
            .unwrap_or_else(|| "null".to_string());

        format!(
            "{{\"stage\":\"{stage}\",\"stats\":{{\"txPackets\":{tx_packets},\
             \"txBytes\":{tx_bytes},\"rxPackets\":{rx_packets},\
             \"rxBytes\":{rx_bytes}}},\"gateway\":{gateway},\
             \"connectedAt\":{connected_at},\"message\":{message},\
             \"tunnelMode\":{tunnel_mode},\"tunnelDeviceUp\":{device_up}}}",
            stage = snapshot.stage.wire(),
            tx_packets = counters.tx_packets,
            tx_bytes = counters.tx_bytes,
            rx_packets = counters.rx_packets,
            rx_bytes = counters.rx_bytes,
            gateway = gateway,
            connected_at = snapshot.connected_at_millis,
            message = message,
            tunnel_mode = snapshot.tunnel_mode,
            device_up = self.device.is_running() || self.helper_running(),
        )
    }

    pub fn tunnel_device_available(&self) -> bool {
        TunnelDevice::available()
    }

    pub fn drain_logs(&self) -> String {
        let receiver = self.log_rx.lock().unwrap();
        let mut chunk = String::new();
        while let Ok(line) = receiver.try_recv() {
            chunk.push_str(&line);
            chunk.push('\n');
        }
        chunk
    }

    pub fn read_logs(&self) -> String {
        self.logs.lock().unwrap().join("\n")
    }

    pub fn clear_logs(&self) {
        self.logs.lock().unwrap().clear();
    }

    fn log_from(&self, source: &str, line: impl Into<String>) {
        let line = line.into();
        let trimmed = line.trim_end();
        if trimmed.is_empty() {
            return;
        }

        if source == psiphon::CORE_PSIPHON {
            if let Some(notice) = psiphon::parse_notice(trimmed) {
                if let psiphon::Notice::RouteBypass(address) = &notice {
                    if !self.chained() {
                        let mut observed = self.observed_gateway.lock().unwrap();
                        if observed.as_deref() != Some(address.as_str()) {
                            *observed = Some(address.clone());
                            drop(observed);
                            let mut snapshot = self.snapshot.lock().unwrap();
                            snapshot.gateway = Some(address.clone());
                        }
                    }
                }
                if let psiphon::Notice::Tunnels(count) = notice {
                    *self.tunnel_count.lock().unwrap() = count;
                }
                if let Some(readable) = psiphon::describe(trimmed) {
                    self.log(format!("[{source}] {readable}"));
                }
                return;
            }
        }

        if drops_tunnel(trimmed) {
            self.tunnel_dropped.store(true, Ordering::SeqCst);
        }

        if trimmed.contains("login-code-needed") {
            *self.code_wait_until.lock().unwrap() = Some(Instant::now() + LOGIN_CODE_WAIT);
        }

        if let Some(peer) = gateway_from_log(trimmed) {
            let mut observed = self.observed_gateway.lock().unwrap();
            if observed.as_deref() != Some(peer.as_str()) {
                *observed = Some(peer.clone());
                drop(observed);
                let mut snapshot = self.snapshot.lock().unwrap();
                snapshot.gateway = Some(peer);
            }
        }
        self.log(format!("[{source}] {trimmed}"));
    }

    fn log(&self, line: impl Into<String>) {
        let line = format!("{} {}", utc_stamp(SystemTime::now()), line.into());
        let mut buffer = self.logs.lock().unwrap();
        buffer.push(line.clone());
        if buffer.len() > RETAINED_LOG_LINES {
            let overflow = buffer.len() - RETAINED_LOG_LINES;
            buffer.drain(0..overflow);
        }
        drop(buffer);
        let _ = self.log_tx.send(line);
    }

    fn publish(&self, stage: Stage, message: Option<String>, gateway: Option<String>) {
        let connected_at = if stage == Stage::Connected {
            SystemTime::now()
                .duration_since(UNIX_EPOCH)
                .map(|value| value.as_millis() as u64)
                .unwrap_or(0)
        } else {
            0
        };

        let tunnel_mode = self
            .active
            .lock()
            .unwrap()
            .as_ref()
            .map(TunnelSettings::tunnel_mode)
            .unwrap_or(false);

        let resolved = gateway.or_else(|| self.observed_gateway.lock().unwrap().clone());

        *self.snapshot.lock().unwrap() = Snapshot {
            stage,
            gateway: resolved,
            connected_at_millis: connected_at,
            message,
            tunnel_mode,
        };
    }

    pub fn core_version(&self) -> String {
        let binary = match self.core_binary.lock().unwrap().clone() {
            Some(path) => path,
            None => return UNAVAILABLE.to_string(),
        };

        match run_version(&binary, "--version") {
            Some(output) => output.lines().next().unwrap_or_default().trim().to_string(),
            None => UNAVAILABLE.to_string(),
        }
    }

    pub fn psiphon_version(&self) -> String {
        let binary = match self.psiphon_binary.lock().unwrap().clone() {
            Some(path) => path,
            None => return UNAVAILABLE.to_string(),
        };

        match run_version(&binary, "-v") {
            Some(output) => summarise_psiphon_version(&output),
            None => UNAVAILABLE.to_string(),
        }
    }

    pub fn connect(self: &Arc<Self>, settings: TunnelSettings, arguments: Vec<String>) {
        self.disconnect();
        self.session.fetch_add(1, Ordering::SeqCst);
        self.shutting_down.store(false, Ordering::SeqCst);
        *self.observed_gateway.lock().unwrap() = settings.manual_gateway();
        *self.active.lock().unwrap() = Some(settings.clone());

        *self.code_wait_until.lock().unwrap() = None;
        let ladder = attempt_ladder(&settings, &arguments);
        self.start_attempt(settings, arguments, ladder, 0);
    }

    fn start_attempt(
        self: &Arc<Self>,
        settings: TunnelSettings,
        arguments: Vec<String>,
        ladder: Vec<Attempt>,
        index: usize,
    ) {
        let attempt = match ladder.get(index) {
            Some(attempt) => attempt.clone(),
            None => return,
        };

        let (settings, staged_arguments) = stage_attempt(&settings, &arguments, &attempt);
        *self.active.lock().unwrap() = Some(settings.clone());

        if ladder.len() > 1 {
            self.log_from(
                settings.core_name(),
                format!(
                    "[*] attempt {} of {}: {} strategy, obfuscation {}, scan {}",
                    index + 1,
                    ladder.len(),
                    attempt.label,
                    attempt.noize,
                    attempt.scan
                ),
            );
        }

        self.spawn_core(
            settings,
            staged_arguments,
            arguments,
            ladder,
            index,
            attempt,
        );
    }

    fn spawn_core(
        self: &Arc<Self>,
        settings: TunnelSettings,
        arguments: Vec<String>,
        base_arguments: Vec<String>,
        ladder: Vec<Attempt>,
        index: usize,
        attempt: Attempt,
    ) {
        let core = settings.core_name();

        let binary = match self.binary_for(&settings) {
            Some(path) => path,
            None => {
                self.log_from(
                    core,
                    format!("[-] {core} core binary path was never registered"),
                );
                self.publish(Stage::Failed, Some("core binary missing".into()), None);
                return;
            }
        };

        if !binary.exists() {
            self.log(format!(
                "[-] {core} core binary not found at {}",
                binary.display()
            ));
            self.publish(Stage::Failed, Some("core binary missing".into()), None);
            return;
        }

        self.publish(Stage::Connecting, None, None);

        let record = crate::tree::record_path(&settings.log_directory());
        let ended = crate::tree::end_leftovers(&record, &self.family_of(&binary));
        if ended > 0 {
            self.log_from(
                core,
                format!("[!] ended {ended} process(es) an earlier run left behind"),
            );
        }

        *self.core_problem.lock().unwrap() = None;
        let mut command = Command::new(&binary);
        command
            .args(&arguments)
            .stdin(Stdio::piped())
            .stdout(Stdio::piped())
            .stderr(Stdio::piped());
        crate::tree::own_group(&mut command);

        {
            if let Some((path, contents)) = settings.psiphon_overlay() {
                if let Some(parent) = std::path::Path::new(&path).parent() {
                    let _ = std::fs::create_dir_all(parent);
                }
                if let Err(error) = std::fs::write(&path, contents) {
                    self.log_from(
                        "app",
                        format!("the psiphon settings could not be written: {error}"),
                    );
                }
            }
            for (key, value) in settings.core_environment() {
                command.env(key, value);
            }
            if settings.runs_psiphon() {
                if let Some(path) = self.psiphon_binary.lock().unwrap().clone() {
                    command.env("AETHER_PSIPHON_BIN", path);
                }
            }
        }

        #[cfg(unix)]
        if settings.tunnel_mode() && net::is_privileged() {
            let dedicated = settings
                .bypass_uid
                .filter(|uid| *uid != net::effective_uid());
            if let Some(uid) = dedicated {
                use std::os::unix::process::CommandExt;
                unsafe {
                    command.pre_exec(move || {
                        if libc::setgid(uid) != 0 || libc::setuid(uid) != 0 {
                            return Err(std::io::Error::last_os_error());
                        }
                        Ok(())
                    });
                }
                self.log_from(
                    self.active_core(),
                    format!("[+] core will run as uid {uid}"),
                );
            }
        }

        let mut child = match command.spawn() {
            Ok(child) => child,
            Err(error) => {
                self.log_from(
                    core,
                    format!("[-] failed to launch the {core} core: {error}"),
                );
                self.publish(Stage::Failed, Some(error.to_string()), None);
                return;
            }
        };

        self.log_from(
            core,
            format!("[+] {core} core started: {}", arguments.join(" ")),
        );

        if let Some(stdout) = child.stdout.take() {
            self.spawn_log_reader(stdout, core);
        }
        if let Some(stderr) = child.stderr.take() {
            self.spawn_log_reader(stderr, core);
        }

        drop(self.core_tree.lock().unwrap().take());
        let tree = crate::tree::Tree::adopt(&child, Some(record));
        *self.core_tree.lock().unwrap() = Some(tree);
        *self.core_input.lock().unwrap() = child.stdin.take();
        *self.core.lock().unwrap() = Some(child);

        let supervisor = Arc::clone(self);
        thread::spawn(move || {
            supervisor.await_validation(settings, base_arguments, ladder, index, attempt)
        });
    }

    fn stop_core(&self) {
        drop(self.core_input.lock().unwrap().take());

        let tree = self.core_tree.lock().unwrap().take();
        let mut guard = self.core.lock().unwrap();
        if let Some(mut child) = guard.take() {
            crate::tree::end(&mut child, tree);
        }
    }

    fn family_of(&self, binary: &Path) -> Vec<PathBuf> {
        let mut family = vec![binary.to_path_buf(), binary.with_file_name("lyrebird")];
        if let Some(psiphon) = self.psiphon_binary.lock().unwrap().clone() {
            family.push(psiphon);
        }
        family
    }

    fn escalate(
        self: &Arc<Self>,
        settings: &TunnelSettings,
        base_arguments: &[String],
        ladder: &[Attempt],
        index: usize,
    ) -> bool {
        if index + 1 >= ladder.len() {
            return false;
        }
        if self.shutting_down.load(Ordering::SeqCst) {
            return false;
        }

        self.log_from(
            settings.core_name(),
            "[*] that strategy did not land, moving on to the next one",
        );

        self.stop_core();
        *self.observed_gateway.lock().unwrap() = settings.manual_gateway();

        let supervisor = Arc::clone(self);
        let settings = settings.clone();
        let base_arguments = base_arguments.to_vec();
        let ladder = ladder.to_vec();
        thread::spawn(move || {
            supervisor.start_attempt(settings, base_arguments, ladder, index + 1)
        });

        true
    }

    fn spawn_log_reader<R: std::io::Read + Send + 'static>(
        self: &Arc<Self>,
        stream: R,
        source: &'static str,
    ) {
        let supervisor = Arc::clone(self);
        thread::spawn(move || {
            let reader = BufReader::new(stream);
            for line in reader.lines().map_while(Result::ok) {
                if let Some(problem) = problem_of(&line) {
                    *supervisor.core_problem.lock().unwrap() = Some(problem);
                }
                supervisor.log_from(source, line);
            }
        });
    }

    fn spawn_log_tail(self: &Arc<Self>, path: PathBuf, source: &'static str) {
        let supervisor = Arc::clone(self);
        thread::spawn(move || {
            let mut offset: u64 = 0;
            let mut pending = String::new();
            let mut draining = true;

            while draining {
                draining = supervisor.device.is_running();

                if let Ok(mut file) = File::open(&path) {
                    let length = file.metadata().map(|value| value.len()).unwrap_or(offset);
                    if length < offset {
                        offset = 0;
                    }
                    if length > MAX_TAILED_LOG_BYTES
                        && OpenOptions::new()
                            .write(true)
                            .truncate(true)
                            .open(&path)
                            .is_ok()
                    {
                        offset = 0;
                        pending.clear();
                        supervisor
                            .log_from(source, "log file grew past its budget and was truncated");
                        continue;
                    }
                    if length > offset && file.seek(SeekFrom::Start(offset)).is_ok() {
                        let mut chunk = String::new();
                        if BufReader::new(&mut file).read_to_string(&mut chunk).is_ok() {
                            offset += chunk.len() as u64;
                            pending.push_str(&chunk);
                            while let Some(index) = pending.find('\n') {
                                let line: String = pending.drain(..=index).collect();
                                let line = line.trim_end().to_string();
                                if !line.is_empty() {
                                    supervisor.log_from(source, line);
                                }
                            }
                        }
                    }
                }

                if draining {
                    thread::sleep(Duration::from_millis(400));
                }
            }

            let remainder = pending.trim_end();
            if !remainder.is_empty() {
                supervisor.log_from(source, remainder.to_string());
            }
        });
    }

    fn await_validation(
        self: Arc<Self>,
        settings: TunnelSettings,
        base_arguments: Vec<String>,
        ladder: Vec<Attempt>,
        index: usize,
        attempt: Attempt,
    ) {
        self.publish(Stage::Validating, None, None);

        let budget = attempt.budget;
        self.log_from(
            "aether",
            format!(
                "[*] waiting up to {}s for the tunnel on scan mode {}",
                budget.as_secs(),
                settings.scan_mode
            ),
        );

        let deadline = Instant::now() + budget;
        while Instant::now() < deadline || self.waiting_for_code() {
            if self.shutting_down.load(Ordering::SeqCst) {
                return;
            }

            if !self.core_alive() {
                self.log_from(
                    self.active_core(),
                    "[-] the core stopped before the tunnel came up",
                );
                if self.escalate(&settings, &base_arguments, &ladder, index) {
                    return;
                }
                self.disconnect();
                self.publish(Stage::Failed, Some(self.stop_reason()), None);
                return;
            }

            if probe::socks_reachable(settings.aether_socks_port()) {
                self.log_from(
                    self.active_core(),
                    "[+] socks5 proxy answered a real request",
                );

                if settings.carries_inside() {
                    if let Err(error) = self.raise_chain(&settings) {
                        self.log_from(chain_source(&settings), format!("[-] {error}"));
                        if self.escalate(&settings, &base_arguments, &ladder, index) {
                            return;
                        }
                        self.disconnect();
                        self.publish(Stage::Failed, Some(error), None);
                        return;
                    }
                }

                // For psiphon tunnel mode, wait for the Tunnels notice with count > 0
                // which means at least one tunnel is active
                if settings.tunnel_mode() && settings.psiphon_only() {
                    let start = Instant::now();
                    let deadline = start + Duration::from_secs(3);
                    while Instant::now() < deadline {
                        if *self.tunnel_count.lock().unwrap() > 0 {
                            break;
                        }
                        thread::sleep(Duration::from_millis(50));
                    }
                }

                let gateway = settings.manual_gateway();

                if settings.tunnel_mode() {
                    if let Err(error) = self.raise_device(&settings) {
                        self.log_from(
                            self.active_core(),
                            format!("[-] tunnel mode unavailable: {error}"),
                        );
                        self.publish(Stage::Connected, Some(error), gateway);
                        return;
                    }
                } else if settings.system_proxy_mode() {
                    if let Err(error) = self.raise_system_proxy(&settings) {
                        self.log_from("aether", format!("[-] system proxy unavailable: {error}"));
                        self.publish(Stage::Connected, Some(error), gateway);
                        return;
                    }
                }

                self.publish(Stage::Connected, None, gateway.clone());
                self.watch_core(gateway);
                return;
            }

            thread::sleep(VALIDATION_INTERVAL);
        }

        self.log_from(
            "aether",
            format!(
                "[-] no working tunnel after {}s on scan mode {}",
                budget.as_secs(),
                settings.scan_mode
            ),
        );
        if self.escalate(&settings, &base_arguments, &ladder, index) {
            return;
        }
        self.disconnect();
        self.publish(Stage::Failed, Some("validation timeout".into()), None);
    }

    fn waiting_for_code(&self) -> bool {
        self.code_wait_until
            .lock()
            .unwrap()
            .is_some_and(|until| Instant::now() < until)
    }

    fn raise_chain(self: &Arc<Self>, settings: &TunnelSettings) -> Result<(), String> {
        let (source, name, budget) = if settings.tor_chain() {
            (chain_source(settings), "tor", CHAIN_TOR_BUDGET)
        } else {
            (chain_source(settings), "psiphon", CHAIN_PSIPHON_BUDGET)
        };
        self.log_from(
            source,
            format!(
                "[*] aether is up on {}; starting {name} through it",
                settings.aether_socks_port()
            ),
        );

        let deadline = Instant::now() + budget;
        while Instant::now() < deadline {
            if self.shutting_down.load(Ordering::SeqCst) {
                return Err("cancelled".to_string());
            }
            if !self.core_alive() {
                return Err("the core stopped before the chain came up".to_string());
            }
            if probe::socks_reachable(settings.socks_port) {
                self.log_from(
                    source,
                    format!("[+] the chain is up: traffic goes through aether, then {name}"),
                );
                return Ok(());
            }
            thread::sleep(VALIDATION_INTERVAL);
        }

        Err(format!(
            "{name} did not come up through aether within {}s",
            budget.as_secs()
        ))
    }

    fn chained(&self) -> bool {
        self.active
            .lock()
            .unwrap()
            .as_ref()
            .map(TunnelSettings::uses_chain)
            .unwrap_or(false)
    }

    fn watch_core(self: &Arc<Self>, gateway: Option<String>) {
        let session = self.session.load(Ordering::SeqCst);
        self.tunnel_dropped.store(false, Ordering::SeqCst);
        let mut reconnecting = false;
        let mut next_check = Instant::now();

        loop {
            thread::sleep(CORE_WATCH_INTERVAL);

            if self.shutting_down.load(Ordering::SeqCst)
                || self.session.load(Ordering::SeqCst) != session
            {
                return;
            }

            if !self.core_alive() {
                self.log_from(
                    self.active_core(),
                    "[-] a core stopped after the tunnel was up",
                );
                self.disconnect();
                self.publish(Stage::Failed, Some(self.stop_reason()), gateway);
                return;
            }

            if !reconnecting && self.tunnel_dropped.swap(false, Ordering::SeqCst) {
                reconnecting = true;
                next_check = Instant::now() + RECOVERY_INTERVAL;
                self.log_from(
                    "aether",
                    "[*] the tunnel dropped, waiting for the core to bring it back",
                );
                self.restage(Stage::Reconnecting);
                continue;
            }

            if reconnecting && Instant::now() >= next_check {
                next_check = Instant::now() + RECOVERY_INTERVAL;
                if self.tunnel_answers() {
                    reconnecting = false;
                    self.tunnel_dropped.store(false, Ordering::SeqCst);
                    self.log_from("aether", "[+] the tunnel is back");
                    self.restage(Stage::Connected);
                }
            }
        }
    }

    fn tunnel_answers(&self) -> bool {
        let Some(settings) = self.active.lock().unwrap().clone() else {
            return false;
        };
        if !probe::socks_reachable(settings.aether_socks_port()) {
            return false;
        }
        !settings.carries_inside() || probe::socks_reachable(settings.socks_port)
    }

    fn restage(&self, stage: Stage) {
        let mut snapshot = self.snapshot.lock().unwrap();
        snapshot.stage = stage;
        snapshot.message = None;
    }

    fn stop_reason(&self) -> String {
        let deadline = Instant::now() + Duration::from_millis(300);
        loop {
            if let Some(problem) = self.core_problem.lock().unwrap().clone() {
                return problem;
            }
            if Instant::now() >= deadline {
                return "core stopped".to_string();
            }
            thread::sleep(Duration::from_millis(25));
        }
    }

    fn core_alive(self: &Arc<Self>) -> bool {
        let mut guard = match self.core.lock() {
            Ok(guard) => guard,
            Err(_) => return true,
        };
        match guard.as_mut() {
            Some(child) => !matches!(child.try_wait(), Ok(Some(_))),
            None => false,
        }
    }

    fn raise_device(self: &Arc<Self>, settings: &TunnelSettings) -> Result<(), String> {
        if !TunnelDevice::available() {
            return Err("this build does not embed the tunnel device".to_string());
        }

        if !net::is_privileged() {
            return self.raise_device_elevated(settings);
        }

        let log_path = hev_log_path(settings);
        match OpenOptions::new()
            .write(true)
            .create(true)
            .truncate(true)
            .open(&log_path)
        {
            Ok(mut file) => {
                let _ = file.write_all(b"");
            }
            Err(error) => {
                self.log(format!(
                    "[core] [-] could not prepare the hevtun log file: {error}"
                ));
            }
        }

        self.device.watch_interface(&settings.tunnel_interface);
        self.device.start(settings.hev_config(log_path.to_str()))?;
        self.spawn_log_tail(log_path.clone(), "hevtun");
        self.log(format!(
            "[core] [+] tunnel device requested on {}",
            settings.tunnel_interface
        ));

        if !net::wait_for_interface(&settings.tunnel_interface) {
            self.device.stop();
            return Err(format!(
                "the {} interface never appeared",
                settings.tunnel_interface
            ));
        }

        let bypass_uid = settings.bypass_uid.unwrap_or_else(net::effective_uid);
        let edge = self
            .edge_address()
            .and_then(|raw| crate::settings::edge_ip(&raw));

        match edge {
            Some(address) => self.log_from(
                "aether",
                format!("[+] {address} stays outside the tunnel so the engine can reach it"),
            ),
            None => self.log_from(
                "aether",
                format!(
                    "[!] no edge address seen yet; traffic from uid {bypass_uid} bypasses instead"
                ),
            ),
        }

        let outcome = net::apply_tunnel_routes(
            &settings.tunnel_interface,
            bypass_uid,
            settings.dual_stack(),
            edge,
        );

        for entry in &outcome.applied {
            self.log_from(self.active_core(), format!("[+] {entry}"));
        }
        for entry in &outcome.failures {
            self.log_from(self.active_core(), format!("[-] {entry}"));
        }

        if !outcome.bypass_ready {
            self.device.stop();
            net::revert_tunnel_routes_with_edge(settings.dual_stack(), edge);
            return Err(
                "the engine bypass rule could not be installed, refusing to \
                 route traffic into a loop"
                    .to_string(),
            );
        }

        if !net::tunnel_default_installed() {
            self.device.stop();
            net::revert_tunnel_routes_with_edge(settings.dual_stack(), edge);
            return Err(format!(
                "the default route could not be installed on {}",
                settings.tunnel_interface
            ));
        }

        if settings.redirects_dns() {
            let servers = settings.device_dns_servers();
            match self.resolver.lock().unwrap().apply(&servers) {
                Ok(list) => self.log_from(
                    "aether",
                    format!("[+] resolver redirected through the tunnel: {list}"),
                ),
                Err(error) => self.log_from(
                    "aether",
                    format!("[!] could not redirect the resolver: {error}"),
                ),
            }
        }

        self.log_from(
            self.active_core(),
            "[+] system traffic is now routed through the tunnel",
        );
        Ok(())
    }

    fn raise_system_proxy(self: &Arc<Self>, settings: &TunnelSettings) -> Result<(), String> {
        let host = if settings.allow_lan {
            "127.0.0.1"
        } else {
            settings.bind_host()
        };

        let http_port = settings.http_proxy_port();
        let outcome = self
            .proxy
            .lock()
            .unwrap()
            .apply(host, settings.socks_port, http_port)?;

        self.log_from(
            "aether",
            format!(
                "[+] system proxy points http at {host}:{http_port} and socks at {host}:{} ({outcome})",
                settings.socks_port
            ),
        );
        Ok(())
    }

    fn lower_system_proxy(&self) {
        let mut proxy = self.proxy.lock().unwrap();
        if !proxy.is_active() {
            return;
        }
        proxy.restore();
        drop(proxy);
        self.log_from(self.active_core(), "[-] system proxy settings restored");
    }

    fn edge_address(&self) -> Option<String> {
        let observed = self.observed_gateway.lock().unwrap().clone();

        let raw = observed.or_else(|| {
            self.active
                .lock()
                .unwrap()
                .as_ref()
                .and_then(TunnelSettings::manual_gateway)
        })?;

        // Remove regex escapes that psiphon adds (e.g., "1\.2\.3\.4" -> "1.2.3.4")
        let unescaped = raw.replace(r"\.", ".");

        crate::settings::edge_ip(&unescaped).map(|ip| ip.to_string())
    }

    fn helper_paths(&self, settings: &TunnelSettings) -> helper::Paths {
        let root = if settings.data_dir.trim().is_empty() {
            std::env::temp_dir().join("oblivion")
        } else {
            PathBuf::from(settings.data_dir.trim()).join("tunnel")
        };
        let _ = std::fs::create_dir_all(&root);
        helper::Paths::new(root)
    }

    fn helper_binary(&self) -> Option<PathBuf> {
        let executable = std::env::current_exe().ok()?;
        let directory = executable.parent()?;

        let name = if cfg!(windows) {
            "oblivion-helper.exe"
        } else {
            "oblivion-helper"
        };

        [directory.join(name), directory.join("lib").join(name)]
            .into_iter()
            .find(|candidate| candidate.is_file())
    }

    fn raise_device_elevated(self: &Arc<Self>, settings: &TunnelSettings) -> Result<(), String> {
        let helper_binary = self.helper_binary().ok_or_else(|| {
            "the privileged helper is missing, tunnel mode is unavailable".to_string()
        })?;

        let elevator = net::elevator().ok_or_else(|| {
            "no way to ask for administrator rights was found on this system".to_string()
        })?;

        let paths = self.helper_paths(settings);
        paths.clear();

        let mut staged = settings.clone();
        staged.bypass_uid = Some(staged.bypass_uid.unwrap_or_else(net::effective_uid));
        staged.edge_endpoint = self.edge_address().unwrap_or_default();

        let request = serde_json::to_string(&staged)
            .map_err(|error| format!("could not describe the tunnel: {error}"))?;
        std::fs::write(paths.request(), request)
            .map_err(|error| format!("could not stage the tunnel request: {error}"))?;

        self.log_from(self.active_core(), "[*] asking for administrator rights");

        let mut child = net::spawn_elevated(&elevator, &helper_binary, &paths.root)
            .map_err(|error| format!("the rights prompt could not open: {error}"))?;

        if let Some(stdout) = child.take_stdout() {
            self.spawn_log_reader(stdout, "aether");
        }
        if let Some(stderr) = child.take_stderr() {
            self.spawn_log_reader(stderr, "aether");
        }

        *self.helper.lock().unwrap() = Some(child);

        let deadline = Instant::now() + HELPER_READY_TIMEOUT;
        while Instant::now() < deadline {
            if paths.ready().exists() {
                self.spawn_log_tail(paths.log(), "hevtun");
                *self.helper_state.lock().unwrap() = Some(paths);
                self.log_from(
                    self.active_core(),
                    "[+] tunnel mode is live with elevated rights",
                );
                return Ok(());
            }

            if let Ok(reason) = std::fs::read_to_string(paths.error()) {
                let reason = reason.trim().to_string();
                self.stop_helper();
                return Err(if reason.is_empty() {
                    "the privileged helper refused to start".to_string()
                } else {
                    reason
                });
            }

            if !self.helper_alive() {
                self.stop_helper();
                return Err("the rights prompt was dismissed, staying in proxy mode".to_string());
            }

            thread::sleep(Duration::from_millis(200));
        }

        self.stop_helper();
        Err("the privileged helper never came up".to_string())
    }

    fn helper_alive(&self) -> bool {
        let mut guard = match self.helper.lock() {
            Ok(guard) => guard,
            Err(_) => return true,
        };
        match guard.as_mut() {
            Some(child) => child.is_running(),
            None => false,
        }
    }

    fn stop_helper(&self) {
        let paths = self.helper_state.lock().unwrap().take();

        if let Some(paths) = &paths {
            let _ = std::fs::write(paths.stop(), b"1");
        }

        if let Some(mut child) = self.helper.lock().unwrap().take() {
            let deadline = Instant::now() + HELPER_STOP_TIMEOUT;
            while Instant::now() < deadline {
                if !child.is_running() {
                    break;
                }
                thread::sleep(Duration::from_millis(100));
            }
        }

        if let Some(paths) = &paths {
            paths.clear();
        }
    }

    fn helper_counters(&self) -> Option<crate::tunnel::Counters> {
        let guard = self.helper_state.lock().unwrap();
        let paths = guard.as_ref()?;
        let (tx_packets, tx_bytes, rx_packets, rx_bytes) = helper::read_stats(&paths.stats())?;
        Some(crate::tunnel::Counters {
            tx_packets,
            tx_bytes,
            rx_packets,
            rx_bytes,
        })
    }

    fn helper_running(&self) -> bool {
        self.helper_state.lock().unwrap().is_some()
    }

    fn lower_device(&self) {
        if self.helper_running() {
            self.stop_helper();
            self.log_from(
                self.active_core(),
                "[-] tunnel mode stopped and routes restored",
            );
            return;
        }

        if !self.device.is_running() {
            return;
        }

        let dual = self
            .active
            .lock()
            .unwrap()
            .as_ref()
            .map(TunnelSettings::dual_stack)
            .unwrap_or(false);

        let mut resolver = self.resolver.lock().unwrap();
        if resolver.is_active() {
            resolver.restore();
            self.log_from(self.active_core(), "[-] resolver restored");
        }
        drop(resolver);

        net::revert_tunnel_routes(dual);
        self.device.stop();
        self.log_from(
            self.active_core(),
            "[-] tunnel device stopped and routes restored",
        );
    }

    pub fn disconnect(&self) {
        self.shutting_down.store(true, Ordering::SeqCst);
        self.lower_system_proxy();
        self.lower_device();

        drop(self.core_input.lock().unwrap().take());

        let tree = self.core_tree.lock().unwrap().take();
        let mut guard = self.core.lock().unwrap();
        if let Some(mut child) = guard.take() {
            self.publish(Stage::Disconnecting, None, None);
            crate::tree::end(&mut child, tree);
            self.log_from(self.active_core(), "[-] core stopped");
        }
        drop(guard);

        *self.observed_gateway.lock().unwrap() = None;
        self.publish(Stage::Disconnected, None, None);
    }
}

impl Default for Supervisor {
    fn default() -> Self {
        Self::new()
    }
}

#[cfg(test)]
mod gateway_log_tests {
    use super::gateway_from_log;

    #[test]
    fn every_line_the_core_uses_to_name_an_edge_is_recognised() {
        let cases: [(&str, &str); 7] = [
            (
                "[aether] [+] using forced peer 162.159.198.1:443 (probe skipped)",
                "162.159.198.1:443",
            ),
            (
                "[aether] [+] using cloudflare edge 188.114.96.1:2408",
                "188.114.96.1:2408",
            ),
            (
                "[aether] [+] selected MASQUE gateway 162.159.197.3:443 (rtt 84ms)",
                "162.159.197.3:443",
            ),
            (
                "[aether] [+] selected WireGuard endpoint 162.159.192.1:894 (rtt 61ms)",
                "162.159.192.1:894",
            ),
            (
                "[aether] [+] the assigned endpoint 162.159.197.2:443 works; skipping the scan",
                "162.159.197.2:443",
            ),
            (
                "[aether] [+] cached gateway 162.159.196.1:443 still works; skipping scan",
                "162.159.196.1:443",
            ),
            (
                "[aether] [+] cached endpoint 188.114.97.1:500 still works (rtt 70ms); skipping scan",
                "188.114.97.1:500",
            ),
        ];

        for (line, expected) in cases {
            assert_eq!(
                gateway_from_log(line).as_deref(),
                Some(expected),
                "no edge was read out of: {line}"
            );
        }
    }

    #[test]
    fn a_gateway_being_tried_or_given_up_is_not_taken_for_the_one_in_use() {
        for line in [
            "[aether] [*] retrying last known-good gateway 162.159.195.1:443 before rescanning",
            "[aether] [-] last known-good gateway 162.159.195.1:443 no longer responds; rescanning",
            "[aether] [*] verifying cached gateway 162.159.196.1:443 before reuse",
            "[aether] [-] cached gateway 162.159.196.1:443 no longer answers; trying the next one",
            "[aether] [-] the assigned endpoint 162.159.197.2:443 did not answer; falling back to scanning",
        ] {
            assert_eq!(gateway_from_log(line), None, "{line}");
        }
    }

    #[test]
    fn a_dropped_tunnel_is_told_apart_from_a_running_one() {
        for line in [
            "[aether] [wg] no valid data from peer 1.2.3.4:2408 in 30s; tunnel considered dead",
            "[aether] [-] MASQUE tunnel closed; reconnecting",
            "[aether] [-] WireGuard tunnel ended: timed out; reconnecting",
            "[aether] [-] psiphon lost its tunnel; it is reconnecting",
            "[aether] [-] exit location changed to IR; reconnecting",
        ] {
            assert!(super::drops_tunnel(line), "{line}");
        }
        for line in [
            "[aether] [+] using cloudflare edge 188.114.96.1:2408",
            "[aether] --reconnect-secs 2",
            "[aether] [*] reconnecting is allowed with --quick-reconnect",
        ] {
            assert!(!super::drops_tunnel(line), "{line}");
        }
    }

    #[test]
    fn the_outer_hop_is_what_a_gool_line_yields() {
        let line = "[aether] [+] using cloudflare edge 162.159.192.1:2408 (outer) \
                    and 188.114.96.1:894 (inner)";
        assert_eq!(
            gateway_from_log(line).as_deref(),
            Some("162.159.192.1:2408")
        );
    }

    #[test]
    fn a_line_that_names_no_edge_yields_nothing() {
        for line in [
            "[aether] [+] selected protocol: WARP-in-WARP (gool)",
            "[aether] [+] using ECHConfigList from AETHER_ECH",
            "[aether] [*] scan mode=balanced ip=ipv4 candidates=812",
            "",
        ] {
            assert_eq!(gateway_from_log(line), None, "unexpected edge in: {line}");
        }
    }
}

#[cfg(test)]
mod snapshot_tests {
    use super::{escape, problem_of};

    #[test]
    fn the_reason_a_core_gives_is_pulled_out_of_its_error() {
        assert_eq!(
            problem_of(
                "Error: Other(\"the socks5 listener cannot use 127.0.0.1:1819: Address already in use (os error 98)\")"
            )
            .as_deref(),
            Some("the socks5 listener cannot use 127.0.0.1:1819: Address already in use (os error 98)")
        );
        assert_eq!(
            problem_of("Error: Api(\"too many registrations\")").as_deref(),
            Some("too many registrations")
        );
        assert_eq!(
            problem_of("Error: Other(\"he said \\\"hi\\\"\")").as_deref(),
            Some("he said \"hi\"")
        );
        assert_eq!(
            problem_of("Error: something broke").as_deref(),
            Some("something broke")
        );
        assert_eq!(
            problem_of("[2026-10-15T10:00:00Z INFO  aether] [+] ready"),
            None
        );
        assert_eq!(problem_of("Error:   "), None);
    }

    #[test]
    fn quotes_and_backslashes_are_escaped() {
        assert_eq!(escape(r#"a "b" \c"#), r#"a \"b\" \\c"#);
    }

    #[test]
    fn a_message_carrying_newlines_stays_valid_json() {
        let rendered = format!(
            "{{\"message\":\"{}\"}}",
            escape("line one\nline two\ttabbed")
        );
        let parsed: serde_json::Value =
            serde_json::from_str(&rendered).expect("the snapshot must stay parseable");
        assert_eq!(parsed["message"], "line one\nline two\ttabbed");
    }

    #[test]
    fn other_control_characters_are_escaped_rather_than_emitted_raw() {
        let rendered = format!("{{\"message\":\"{}\"}}", escape("bell\u{07}here"));
        let parsed: serde_json::Value =
            serde_json::from_str(&rendered).expect("the snapshot must stay parseable");
        assert_eq!(parsed["message"], "bell\u{07}here");
    }
}

#[cfg(test)]
mod version_tests {
    use super::*;

    const STAMPED: &str = "Psiphon Console Client\n  \
        Build Date: 2026-08-27T23:09:48+00:00\n  \
        Built With: go1.26.7\n  \
        Repository: https://github.com/CluvexStudio/psiphon-tunnel-core.git\n  \
        Revision: 34e24fb\n";

    const UNSTAMPED: &str =
        "Psiphon Console Client\n  Build Date: \n  Built With: \n  Repository: \n  Revision: \n";

    #[test]
    fn the_revision_is_pulled_out_of_the_console_client_banner() {
        assert_eq!(summarise_psiphon_version(STAMPED), "psiphon 34e24fb");
    }

    #[test]
    fn a_build_without_ldflags_says_so_instead_of_echoing_the_banner() {
        let summary = summarise_psiphon_version(UNSTAMPED);
        assert_eq!(summary, "psiphon");
        assert!(!summary.contains("Console Client"));
    }

    #[test]
    fn a_repository_url_does_not_confuse_the_field_reader() {
        assert!(!summarise_psiphon_version(STAMPED).contains("github.com"));
    }
}

#[cfg(test)]
mod strategy_tests {
    use super::*;

    fn settings_from(json: &str) -> TunnelSettings {
        serde_json::from_str(json).expect("settings should parse")
    }

    #[test]
    fn a_fresh_install_tries_a_fast_attempt_first() {
        let ladder = attempt_ladder(&settings_from("{}"), &[]);
        assert_eq!(ladder.len(), 2);
        assert_eq!(ladder[0].label, "fast");
        assert_eq!(ladder[0].noize, "off");
        assert_eq!(ladder[0].scan, "turbo");
        assert!(ladder[0].budget < ladder[1].budget);
        assert_eq!(ladder[1].label, "configured");
        assert_eq!(ladder[1].noize, "balanced");
        assert_eq!(ladder[1].scan, "balanced");
    }

    #[test]
    fn log_lines_carry_a_utc_timestamp() {
        let at = |seconds: u64, millis: u64| {
            utc_stamp(UNIX_EPOCH + Duration::from_millis(seconds * 1000 + millis))
        };
        assert_eq!(at(0, 0), "1970-01-01T00:00:00.000Z");
        assert_eq!(at(951_825_600, 0), "2000-02-29T12:00:00.000Z");
        assert_eq!(at(1_797_686_704, 14), "2026-12-19T13:25:04.014Z");
        assert_eq!(at(4_107_542_400, 999), "2100-03-01T00:00:00.999Z");
    }

    #[test]
    fn an_organization_account_gets_one_attempt_so_a_sign_in_code_is_not_cut_short() {
        let arguments = vec!["--team".to_string(), "example".to_string()];
        let ladder = attempt_ladder(&settings_from("{}"), &arguments);
        assert_eq!(ladder.len(), 1);
        assert_eq!(ladder[0].label, "configured");
    }

    #[test]
    fn turning_the_strategy_off_leaves_one_attempt() {
        let ladder = attempt_ladder(&settings_from(r#"{"fastFirstConnect":false}"#), &[]);
        assert_eq!(ladder.len(), 1);
        assert_eq!(ladder[0].label, "configured");
    }

    #[test]
    fn settings_that_already_match_the_fast_attempt_are_not_repeated() {
        let ladder = attempt_ladder(
            &settings_from(r#"{"obfuscation":"off","scanMode":"turbo"}"#),
            &[],
        );
        assert_eq!(ladder.len(), 1);
        assert_eq!(ladder[0].label, "configured");
    }

    #[test]
    fn psiphon_has_no_obfuscation_ladder() {
        let ladder = attempt_ladder(&settings_from(r#"{"core":"psiphon"}"#), &[]);
        assert_eq!(ladder.len(), 1);
    }

    #[test]
    fn tor_alone_or_carrying_warp_gets_one_attempt_with_time_for_tor() {
        let plain = attempt_ladder(&settings_from(r#"{"fastFirstConnect":false}"#), &[]);
        for core in ["tor", "tor-reverse", "psiphon-reverse"] {
            let ladder = attempt_ladder(&settings_from(&format!(r#"{{"core":"{core}"}}"#)), &[]);
            assert_eq!(ladder.len(), 1, "{core}");
            assert!(ladder[0].budget > plain[0].budget, "{core}");
        }
    }

    #[test]
    fn tor_inside_warp_keeps_the_fast_ladder_for_warp() {
        let ladder = attempt_ladder(&settings_from(r#"{"core":"tor-chain"}"#), &[]);
        assert_eq!(ladder.len(), 2);
        assert_eq!(ladder[0].label, "fast");
    }

    #[test]
    fn staging_an_attempt_rewrites_the_core_arguments() {
        let settings = settings_from("{}");
        let arguments = vec![
            "--bind".to_string(),
            "127.0.0.1:1819".to_string(),
            "--noize".to_string(),
            "balanced".to_string(),
            "--scan".to_string(),
            "balanced".to_string(),
        ];

        let ladder = attempt_ladder(&settings, &[]);
        let (staged, staged_arguments) = stage_attempt(&settings, &arguments, &ladder[0]);

        assert_eq!(staged.noize(), "off");
        assert_eq!(staged.scan_mode, "turbo");
        assert_eq!(
            staged_arguments,
            vec![
                "--bind".to_string(),
                "127.0.0.1:1819".to_string(),
                "--noize".to_string(),
                "off".to_string(),
                "--scan".to_string(),
                "turbo".to_string(),
            ]
        );
    }

    #[test]
    fn automatic_obfuscation_keeps_the_fast_attempt_and_drops_the_flag_after_it() {
        let settings = settings_from(r#"{"obfuscation":"auto","noizeProfile":"auto"}"#);
        let arguments = vec![
            "--bind".to_string(),
            "127.0.0.1:1819".to_string(),
            "--scan".to_string(),
            "balanced".to_string(),
        ];

        let ladder = attempt_ladder(&settings, &[]);
        assert_eq!(ladder.len(), 2);

        let (fast, fast_arguments) = stage_attempt(&settings, &arguments, &ladder[0]);
        assert_eq!(fast.noize(), "off");
        assert!(fast_arguments
            .windows(2)
            .any(|pair| pair == ["--noize", "off"]));

        let (configured, configured_arguments) = stage_attempt(&settings, &arguments, &ladder[1]);
        assert!(!configured_arguments.contains(&"--noize".to_string()));
        assert!(configured
            .core_environment()
            .iter()
            .all(|(key, _)| key != "AETHER_NOIZE"));
    }

    #[test]
    fn a_stray_noize_flag_goes_with_its_value() {
        let mut arguments = vec![
            "--noize".to_string(),
            "auto".to_string(),
            "--scan".to_string(),
            "turbo".to_string(),
        ];
        remove_flag(&mut arguments, "--noize");
        assert_eq!(arguments, vec!["--scan".to_string(), "turbo".to_string()]);
    }

    #[test]
    fn a_missing_flag_is_appended_rather_than_dropped() {
        let mut arguments = vec!["--bind".to_string(), "127.0.0.1:1819".to_string()];
        override_flag(&mut arguments, "--noize", "off");
        assert_eq!(arguments.last(), Some(&"off".to_string()));
        assert!(arguments.contains(&"--noize".to_string()));
    }

    #[test]
    fn the_staged_attempt_rewrites_the_noize_and_scan_flags() {
        let settings = settings_from("{}");
        let ladder = attempt_ladder(&settings, &[]);
        let arguments = vec![
            "--scan".to_string(),
            "balanced".to_string(),
            "--noize".to_string(),
            "balanced".to_string(),
        ];
        let (staged, staged_arguments) = stage_attempt(&settings, &arguments, &ladder[0]);

        assert_eq!(staged.scan_mode, "turbo");
        assert_eq!(staged.noize(), "off");
        assert_eq!(staged_arguments, vec!["--scan", "turbo", "--noize", "off"]);
    }
}
