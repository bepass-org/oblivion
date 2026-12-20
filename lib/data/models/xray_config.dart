import 'dart:convert';

import '../../core/text/latin_digits.dart';

enum CoreEngine {
  aether('aether'),
  xray('xray');

  const CoreEngine(this.wire);

  final String wire;

  static CoreEngine fromWire(String? value) =>
      values.firstWhere((e) => e.wire == value, orElse: () => aether);
}

class XrayLinkError implements Exception {
  const XrayLinkError(this.reason);

  final String reason;

  @override
  String toString() => reason;
}

class XrayLink {
  const XrayLink({
    required this.protocol,
    required this.address,
    required this.port,
    required this.id,
    required this.remark,
    required this.network,
    required this.security,
    required this.params,
    this.password = '',
    this.method = '',
    this.alterId = 0,
  });

  final String protocol;
  final String address;
  final int port;
  final String id;
  final String password;
  final String method;
  final int alterId;
  final String remark;
  final String network;
  final String security;
  final Map<String, String> params;

  String get serverName {
    final sni = params['sni']?.trim();
    if (sni != null && sni.isNotEmpty) return sni;
    final host = params['host']?.trim();
    if (host != null && host.isNotEmpty) return host.split(',').first.trim();
    return address;
  }

  bool get usesTls => security == 'tls' || security == 'reality';

  String get label => remark.isNotEmpty ? remark : '$address:$port';

  static XrayLink parse(String input) {
    final raw = input.trim();
    final scheme = raw.split('://').first.toLowerCase();
    return switch (scheme) {
      'vless' => _parseVless(raw),
      'trojan' => _parseTrojan(raw),
      'vmess' => _parseVmess(raw),
      'ss' => _parseShadowsocks(raw),
      _ => throw XrayLinkError('unsupported link: $scheme'),
    };
  }

  static bool looksLikeLink(String input) {
    final value = input.trim().toLowerCase();
    return value.startsWith('vless://') ||
        value.startsWith('vmess://') ||
        value.startsWith('trojan://') ||
        value.startsWith('ss://');
  }

  static XrayLink _parseVless(String raw) {
    final uri = Uri.parse(raw);
    final id = Uri.decodeComponent(uri.userInfo);
    if (id.isEmpty) throw const XrayLinkError('vless link has no id');
    final params = _query(uri);
    return XrayLink(
      protocol: 'vless',
      address: _host(uri),
      port: _port(uri, 443),
      id: id,
      remark: _remark(uri),
      network: params['type'] ?? 'tcp',
      security: params['security'] ?? 'none',
      params: params,
    );
  }

  static XrayLink _parseTrojan(String raw) {
    final uri = Uri.parse(raw);
    final password = Uri.decodeComponent(uri.userInfo);
    if (password.isEmpty) {
      throw const XrayLinkError('trojan link has no password');
    }
    final params = _query(uri);
    return XrayLink(
      protocol: 'trojan',
      address: _host(uri),
      port: _port(uri, 443),
      id: '',
      password: password,
      remark: _remark(uri),
      network: params['type'] ?? 'tcp',
      security: params['security'] ?? 'tls',
      params: params,
    );
  }

  static XrayLink _parseVmess(String raw) {
    final encoded = raw.substring('vmess://'.length).trim();
    final Map<String, dynamic> json;
    try {
      json = jsonDecode(
        utf8.decode(base64.decode(_pad(encoded))),
      ) as Map<String, dynamic>;
    } catch (_) {
      throw const XrayLinkError('vmess link is not valid base64 json');
    }
    String field(String key) => (json[key] ?? '').toString().trim();
    final network = field('net').isEmpty ? 'tcp' : field('net');
    final tls = field('tls');
    final params = <String, String>{
      if (field('host').isNotEmpty) 'host': field('host'),
      if (field('path').isNotEmpty) 'path': field('path'),
      if (field('sni').isNotEmpty) 'sni': field('sni'),
      if (field('alpn').isNotEmpty) 'alpn': field('alpn'),
      if (field('fp').isNotEmpty) 'fp': field('fp'),
      if (field('type').isNotEmpty) 'headerType': field('type'),
      if (network == 'grpc' && field('path').isNotEmpty)
        'serviceName': field('path'),
    };
    final address = field('add');
    if (address.isEmpty) throw const XrayLinkError('vmess link has no address');
    return XrayLink(
      protocol: 'vmess',
      address: address,
      port: int.tryParse(latinDigits(field('port'))) ?? 443,
      id: field('id'),
      alterId: int.tryParse(latinDigits(field('aid'))) ?? 0,
      remark: field('ps'),
      network: network,
      security: tls.isEmpty || tls == 'none' ? 'none' : 'tls',
      params: params,
    );
  }

  static XrayLink _parseShadowsocks(String raw) {
    final hash = raw.indexOf('#');
    final remark = hash >= 0
        ? Uri.decodeComponent(raw.substring(hash + 1))
        : '';
    var body = hash >= 0
        ? raw.substring('ss://'.length, hash)
        : raw.substring('ss://'.length);
    var query = '';
    final mark = body.indexOf('?');
    if (mark >= 0) {
      query = body.substring(mark + 1);
      body = body.substring(0, mark);
    }
    String method;
    String password;
    String host;
    int port;
    final at = body.lastIndexOf('@');
    if (at >= 0) {
      final creds = utf8.decode(base64.decode(_pad(body.substring(0, at))));
      final colon = creds.indexOf(':');
      if (colon < 0) {
        throw const XrayLinkError('shadowsocks link has no method');
      }
      method = creds.substring(0, colon);
      password = creds.substring(colon + 1);
      final hostPort = body.substring(at + 1);
      final split = hostPort.lastIndexOf(':');
      host = hostPort.substring(0, split);
      port = int.tryParse(latinDigits(hostPort.substring(split + 1))) ?? 443;
    } else {
      final decoded = utf8.decode(base64.decode(_pad(body)));
      final at2 = decoded.lastIndexOf('@');
      final creds = decoded.substring(0, at2);
      final hostPort = decoded.substring(at2 + 1);
      final colon = creds.indexOf(':');
      method = creds.substring(0, colon);
      password = creds.substring(colon + 1);
      final split = hostPort.lastIndexOf(':');
      host = hostPort.substring(0, split);
      port = int.tryParse(latinDigits(hostPort.substring(split + 1))) ?? 443;
    }
    final params = <String, String>{};
    for (final pair in query.split('&')) {
      if (pair.isEmpty) continue;
      final eq = pair.indexOf('=');
      if (eq < 0) continue;
      params[pair.substring(0, eq)] = Uri.decodeComponent(
        pair.substring(eq + 1),
      );
    }
    return XrayLink(
      protocol: 'shadowsocks',
      address: host,
      port: port,
      id: '',
      password: password,
      method: method,
      remark: remark,
      network: 'tcp',
      security: 'none',
      params: params,
    );
  }

  static Map<String, String> _query(Uri uri) {
    final map = <String, String>{};
    uri.queryParameters.forEach((key, value) {
      final trimmed = value.trim();
      if (trimmed.isNotEmpty) map[key] = trimmed;
    });
    return map;
  }

  static String _host(Uri uri) {
    final host = uri.host;
    if (host.isEmpty) throw const XrayLinkError('link has no address');
    return host.startsWith('[') && host.endsWith(']')
        ? host.substring(1, host.length - 1)
        : host;
  }

  static int _port(Uri uri, int fallback) => uri.hasPort ? uri.port : fallback;

  static String _remark(Uri uri) =>
      uri.fragment.isEmpty ? '' : Uri.decodeComponent(uri.fragment);

  static String _pad(String value) {
    final clean = value.replaceAll('-', '+').replaceAll('_', '/').trim();
    final mod = clean.length % 4;
    return mod == 0 ? clean : clean + '=' * (4 - mod);
  }

  Map<String, dynamic> toOutbound() {
    final outbound = <String, dynamic>{
      'tag': 'proxy',
      'protocol': protocol == 'shadowsocks' ? 'shadowsocks' : protocol,
      'settings': _settings(),
      'streamSettings': _streamSettings(),
    };
    return outbound;
  }

  Map<String, dynamic> _settings() {
    switch (protocol) {
      case 'vless':
        final user = <String, dynamic>{'id': id, 'encryption': 'none'};
        final flow = params['flow'];
        if (flow != null && flow.isNotEmpty) user['flow'] = flow;
        return {
          'vnext': [
            {
              'address': address,
              'port': port,
              'users': [user],
            },
          ],
        };
      case 'vmess':
        return {
          'vnext': [
            {
              'address': address,
              'port': port,
              'users': [
                {'id': id, 'alterId': alterId, 'security': 'auto'},
              ],
            },
          ],
        };
      case 'trojan':
        return {
          'servers': [
            {'address': address, 'port': port, 'password': password},
          ],
        };
      case 'shadowsocks':
        return {
          'servers': [
            {
              'address': address,
              'port': port,
              'method': method,
              'password': password,
            },
          ],
        };
      default:
        throw XrayLinkError('cannot build $protocol');
    }
  }

  Map<String, dynamic> _streamSettings() {
    final stream = <String, dynamic>{
      'network': _network(),
      'security': security == 'none' ? 'none' : security,
    };
    switch (security) {
      case 'tls':
        stream['tlsSettings'] = _tls();
      case 'reality':
        stream['realitySettings'] = _reality();
    }
    switch (_network()) {
      case 'ws':
        stream['wsSettings'] = {
          'path': params['path'] ?? '/',
          if (params['host'] != null) 'headers': {'Host': params['host']},
        };
      case 'grpc':
        stream['grpcSettings'] = {
          'serviceName': params['serviceName'] ?? params['path'] ?? '',
          'multiMode': params['mode'] == 'multi',
        };
      case 'httpupgrade':
        stream['httpupgradeSettings'] = {
          'path': params['path'] ?? '/',
          if (params['host'] != null) 'host': params['host'],
        };
      case 'xhttp':
        stream['xhttpSettings'] = {
          'path': params['path'] ?? '/',
          if (params['host'] != null) 'host': params['host'],
          if (params['mode'] != null) 'mode': params['mode'],
        };
      case 'tcp':
        if (params['headerType'] == 'http') {
          stream['tcpSettings'] = {
            'header': {
              'type': 'http',
              'request': {
                'path': [params['path'] ?? '/'],
                if (params['host'] != null)
                  'headers': {
                    'Host': params['host']!
                        .split(',')
                        .map((e) => e.trim())
                        .toList(),
                  },
              },
            },
          };
        }
    }
    return stream;
  }

  String _network() {
    final value = network.toLowerCase();
    return switch (value) {
      'h2' || 'http' => 'xhttp',
      'tcp' || 'ws' || 'grpc' || 'httpupgrade' || 'xhttp' || 'kcp' => value,
      _ => 'tcp',
    };
  }

  Map<String, dynamic> _tls() {
    final tls = <String, dynamic>{'serverName': serverName};
    final fp = params['fp'];
    tls['fingerprint'] = fp != null && fp.isNotEmpty ? fp : 'chrome';
    final alpn = params['alpn'];
    if (alpn != null && alpn.isNotEmpty) {
      tls['alpn'] = alpn.split(',').map((e) => e.trim()).toList();
    }
    final pinned = params['pinnedPeerCertSha256'] ?? params['pcs'];
    if (pinned != null && pinned.trim().isNotEmpty) {
      tls['pinnedPeerCertSha256'] = pinned.trim();
    }
    final verifyByName = params['verifyPeerCertByName'] ?? params['vcn'];
    if (verifyByName != null && verifyByName.trim().isNotEmpty) {
      tls['verifyPeerCertByName'] = verifyByName.trim();
    } else if (params['allowInsecure'] == '1' ||
        params['allowInsecure'] == 'true') {
      tls['verifyPeerCertByName'] = serverName;
    }
    return tls;
  }

  Map<String, dynamic> _reality() {
    final reality = <String, dynamic>{
      'serverName': serverName,
      'fingerprint': params['fp']?.isNotEmpty == true ? params['fp'] : 'chrome',
      'publicKey': params['pbk'] ?? '',
    };
    final sid = params['sid'];
    if (sid != null && sid.isNotEmpty) reality['shortId'] = sid;
    final spx = params['spx'];
    if (spx != null && spx.isNotEmpty) reality['spiderX'] = spx;
    return reality;
  }
}

const List<String> dialModePresets = <String>[
  'oob.0',
  'oob.0,0',
  'ttl.10',
  'Decoy222.auto.hcaptcha.com',
  'Decoy222.auto.chatgpt.com',
];

const String decoy222Prefix = 'Decoy222.';

bool usesDecoy222(String dialMode) =>
    dialMode.split(';').any((entry) => entry.trim().startsWith(decoy222Prefix));

final RegExp _stepList = RegExp(
  r'^(oob|ttl)[46]?\.(\d{1,3}|_)(,(\d{1,3}|_))*$',
);
final RegExp _decoy222 = RegExp(r'^Decoy222\.[A-Za-z0-9-]+(\.[A-Za-z0-9-]+)+$');

bool isDialMode(String value) {
  final text = value.trim();
  if (text.isEmpty) return false;
  for (final entry in text.split(';')) {
    if (_decoy222.hasMatch(entry)) continue;
    if (!_stepList.hasMatch(entry)) return false;
    final ttl = entry.startsWith('ttl');
    for (final step in entry.substring(entry.indexOf('.') + 1).split(',')) {
      if (step == '_') continue;
      final n = int.parse(step);
      if (n > 255 || (ttl && n < 1)) return false;
    }
  }
  return true;
}

Map<String, dynamic> buildXrayConfig(
  XrayLink link, {
  required int socksPort,
  required String bindHost,
  List<String> dnsServers = const <String>['1.1.1.1', '1.0.0.1'],
  String logLevel = 'warning',
  String dialMode = '',
}) {
  final outbound = link.toOutbound();
  final outbounds = <Map<String, dynamic>>[];
  if (dialMode.trim().isNotEmpty) {
    final stream = outbound['streamSettings'] as Map<String, dynamic>;
    final sockopt =
        (stream['sockopt'] as Map<String, dynamic>?) ?? <String, dynamic>{};
    sockopt['dialMode'] = dialMode.trim();
    stream['sockopt'] = sockopt;
  }
  outbounds.insert(0, outbound);
  return <String, dynamic>{
    'log': {'loglevel': logLevel},
    'dns': {'servers': dnsServers, 'queryStrategy': 'UseIP'},
    'inbounds': [
      {
        'tag': 'socks',
        'listen': bindHost,
        'port': socksPort,
        'protocol': 'socks',
        'settings': {'udp': true, 'auth': 'noauth'},
        'sniffing': {
          'enabled': true,
          'destOverride': ['http', 'tls', 'quic'],
          'routeOnly': false,
        },
      },
    ],
    'outbounds': outbounds,
  };
}
