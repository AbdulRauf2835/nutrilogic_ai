import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;

class GeminiException implements Exception {
  GeminiException(this.message);
  final String message;

  @override
  String toString() => message;
}

class GeminiService {
  GeminiService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Future<Map<String, dynamic>> generatePlan(String prompt) async {
    final apiKey = dotenv.env['GEMINI_API_KEY'];
    if (apiKey == null || apiKey.isEmpty) {
      throw GeminiException('Missing Gemini API key.');
    }

    final uri = Uri.parse(
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key=$apiKey',
    );

    final body = jsonEncode({
      'contents': [
        {
          'parts': [
            {'text': prompt}
          ]
        }
      ],
      'generationConfig': {
        'responseMimeType': 'application/json',
      }
    });

    http.Response response;
    try {
      response = await _client.post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: body,
      );
      if (response.statusCode != 200) {
        await Future.delayed(const Duration(seconds: 2));
        response = await _client.post(
          uri,
          headers: {'Content-Type': 'application/json'},
          body: body,
        );
      }
    } catch (e, stack) {
      debugPrint('GeminiService error: $e');
      debugPrint(stack.toString());
      throw GeminiException('Gemini request failed.');
    }

    if (response.statusCode != 200) {
      throw GeminiException('Gemini error ${response.statusCode}: ${response.body}');
    }

    final payload = jsonDecode(response.body) as Map<String, dynamic>;
    final candidates = payload['candidates'] as List?;
    if (candidates == null || candidates.isEmpty) {
      throw GeminiException('No response from Gemini.');
    }
    final content = (candidates.first as Map)['content'] as Map?;
    final parts = content?['parts'] as List?;
    final text = parts != null && parts.isNotEmpty
        ? (parts.first as Map)['text'] as String?
        : null;
    if (text == null || text.isEmpty) {
      throw GeminiException('Empty response from Gemini.');
    }

    final parsed = _parseJsonFromText(text);
    if (parsed != null) {
      return parsed;
    }
    throw GeminiException('Gemini response was not valid JSON.');
  }

  Map<String, dynamic>? _parseJsonFromText(String text) {
    final direct = _tryDecodeObject(text);
    if (direct != null) {
      return direct;
    }

    final fenced = text
        .replaceAll('```json', '')
        .replaceAll('```JSON', '')
        .replaceAll('```', '')
        .trim();
    final fromFence = _tryDecodeObject(fenced);
    if (fromFence != null) {
      return fromFence;
    }

    final firstBrace = fenced.indexOf('{');
    final lastBrace = fenced.lastIndexOf('}');
    if (firstBrace >= 0 && lastBrace > firstBrace) {
      final sliced = fenced.substring(firstBrace, lastBrace + 1).trim();
      return _tryDecodeObject(sliced);
    }

    return null;
  }

  Map<String, dynamic>? _tryDecodeObject(String source) {
    try {
      final decoded = jsonDecode(source);
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
      if (decoded is Map) {
        return decoded.cast<String, dynamic>();
      }
    } catch (_) {
      return null;
    }
    return null;
  }
}
