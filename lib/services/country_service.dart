import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/country.dart';

class CountryService {
  static const String _baseUrl = 'https://restcountries.com/v3.1';

  Future<Country> fetchByName(String name) async {
    final uri = Uri.parse('$_baseUrl/name/${Uri.encodeComponent(name)}');
    final resp = await http.get(
      uri,
      headers: const {
        'Accept': 'application/json',
      },
    );

    if (resp.statusCode == 200) {
      final decoded = jsonDecode(resp.body);
      if (decoded is List && decoded.isNotEmpty) {
        return Country.fromJson((decoded.first as Map).cast<String, dynamic>());
      }
      throw Exception('No data found for the given country');
    }

    throw Exception('Request failed with status: ${resp.statusCode}');
  }
}
