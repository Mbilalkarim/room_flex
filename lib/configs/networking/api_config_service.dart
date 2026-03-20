import 'dart:convert';
import 'package:flutter/services.dart';

class ApiConfigService {
  static late final String baseUrl;

  static Future<void> initialize() async {
    final String configString = await rootBundle.loadString(
      'assets/config/api_config.json',
    );
    final Map<String, dynamic> configJson = jsonDecode(configString);
    baseUrl = configJson['baseUrl'] ?? 'https://leasio.app/api';
  }
}
