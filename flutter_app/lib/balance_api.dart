import 'dart:convert';

import 'package:http/http.dart' as http;

const apiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'http://10.0.2.2:5000',
);

class DemoBalance {
  const DemoBalance({
    required this.amountMinor,
    required this.currency,
  });

  final int amountMinor;
  final String currency;

  factory DemoBalance.fromJson(Map<String, dynamic> json) {
    final balance = json['balance'];
    if (json['mode'] != 'demo' ||
        json['isDemo'] != true ||
        balance is! Map<String, dynamic> ||
        balance['amountMinor'] is! int ||
        balance['currency'] is! String) {
      throw const FormatException('The API response is not a valid demo balance');
    }

    return DemoBalance(
      amountMinor: balance['amountMinor'] as int,
      currency: balance['currency'] as String,
    );
  }
}

Future<DemoBalance> fetchDemoBalance({http.Client? client}) async {
  final requestClient = client ?? http.Client();
  try {
    final baseUrl = apiBaseUrl.endsWith('/')
        ? apiBaseUrl.substring(0, apiBaseUrl.length - 1)
        : apiBaseUrl;
    final response = await requestClient
        .get(Uri.parse('$baseUrl/api/v1/demo/balance'))
        .timeout(const Duration(seconds: 10));

    if (response.statusCode != 200) {
      throw Exception('Balance API returned HTTP ${response.statusCode}');
    }

    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Balance API returned an invalid response');
    }
    return DemoBalance.fromJson(decoded);
  } finally {
    if (client == null) {
      requestClient.close();
    }
  }
}
