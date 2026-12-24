import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:oblivion/data/models/geo_endpoint.dart';
import 'package:oblivion/data/services/geo_service.dart';

// The keyless reply from https://api.ip2location.io/?ip=8.8.8.8
const _ip2location = <String, dynamic>{
  'ip': '8.8.8.8',
  'country_code': 'US',
  'country_name': 'United States of America',
  'region_name': 'California',
  'city_name': 'Mountain View',
  'latitude': 37.38605,
  'longitude': -122.08385,
  'zip_code': '94043',
  'time_zone': '-08:00',
  'asn': '15169',
  'as': 'Google LLC',
  'is_proxy': false,
};

void main() {
  group('GeoEndpoint.fromLookup', () {
    test('reads the ip2location.io fields, including city_name and as', () {
      final endpoint = GeoEndpoint.fromLookup(_ip2location);
      expect(endpoint, isNotNull);
      expect(endpoint!.ip, '8.8.8.8');
      expect(endpoint.countryCode, 'US');
      expect(endpoint.country, 'United States of America');
      expect(endpoint.city, 'Mountain View');
      expect(endpoint.isp, 'Google LLC');
    });

    test('keeps the fields the other providers already used', () {
      final ipwho = GeoEndpoint.fromLookup(<String, dynamic>{
        'ip': '1.1.1.1',
        'country': 'Australia',
        'country_code': 'AU',
        'city': 'Sydney',
        'connection': <String, dynamic>{'isp': 'Cloudflare, Inc.'},
      });
      expect(ipwho!.city, 'Sydney');
      expect(ipwho.isp, 'Cloudflare, Inc.');

      final ipinfo = GeoEndpoint.fromLookup(<String, dynamic>{
        'ip': '1.1.1.1',
        'city': 'Sydney',
        'country': 'AU',
        'org': 'AS13335 Cloudflare, Inc.',
      });
      expect(ipinfo!.countryCode, 'AU');
      expect(ipinfo.isp, 'Cloudflare, Inc.');
    });
  });

  group('GeoService.lookupDirect', () {
    test(
      'falls back to ip2location.io when the other providers fail',
      () async {
        final asked = <String>[];
        final client = MockClient((request) async {
          asked.add(request.url.host);
          if (request.url.host == 'api.ip2location.io') {
            return http.Response(jsonEncode(_ip2location), 200);
          }
          return http.Response('rate limited', 429);
        });

        final endpoint = await GeoService(client: client).lookupDirect();

        expect(asked.last, 'api.ip2location.io');
        expect(endpoint, isNotNull);
        expect(endpoint!.ip, '8.8.8.8');
        expect(endpoint.countryCode, 'US');
        expect(endpoint.city, 'Mountain View');
        expect(endpoint.isp, 'Google LLC');
      },
    );

    test('skips an ip2location.io error reply', () async {
      final client = MockClient((request) async {
        if (request.url.host == 'api.ip2location.io') {
          return http.Response(
            jsonEncode(<String, dynamic>{
              'error': <String, dynamic>{
                'error_code': 10000,
                'error_message': 'Invalid IP address.',
              },
            }),
            400,
          );
        }
        return http.Response('rate limited', 429);
      });

      final endpoint = await GeoService(client: client).lookupDirect();
      expect(endpoint, isNull);
    });
  });
}
