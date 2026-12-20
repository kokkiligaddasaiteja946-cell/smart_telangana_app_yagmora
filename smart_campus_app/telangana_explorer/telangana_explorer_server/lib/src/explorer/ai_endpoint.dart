import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';

/// Server-side AI endpoint supporting Gemini and Claude without exposing API
/// keys to Flutter Web or mobile clients.
///
/// Configure at least one key in `config/passwords.yaml` (local) or with
/// `serverpod cloud password set`:
/// - `geminiApiKey` (optional override: `geminiModel`)
/// - `anthropicApiKey` (optional override: `anthropicModel`)
class AiEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  static const _defaultGeminiModel = 'gemini-3.8-flash';
  static const _fallbackGeminiModel = 'gemini-3.5-flash-lite';
  static const _defaultClaudeModel = 'claude-sonnet-5-5';

  Future<AiResponse> identifyPlace(
    Session session,
    String imageBase64,
    String mimeType,
  ) async {
    if (imageBase64.isEmpty) {
      throw ArgumentError('Image data cannot be empty.');
    }

    final safeMime = mimeType.trim().isNotEmpty ? mimeType.trim() : 'image/jpeg';

    const prompt = '''
You are an AI tourism assistant specializing in Telangana, India.

Analyze the uploaded photograph carefully.

Try to identify the landmark, monument, temple, college,
fort, tourist destination or other place shown in the image.

Give your response using these exact section labels:

PLACE NAME:
DISTRICT:
CATEGORY:
CONFIDENCE:
VISUAL CLUES:
DESCRIPTION:
HISTORICAL IMPORTANCE:
TOURISM INFORMATION:

Guidelines:
- For CONFIDENCE, state High, Medium, or Low with a brief reason (and approximate percentage if reasonable).
- For VISUAL CLUES, list the specific architectural, natural, or signage features visible in the photo that support your identification.
- Do not invent a place name.
- Do not claim a location with certainty if you are unsure.
- If the image does not show a recognizable landmark, clearly say that the place could not be identified.
- If it may be outside Telangana, mention that.
- Give the response in simple English.
''';

    return _generate(
      session,
      prompt: prompt,
      imageBase64: imageBase64,
      mimeType: safeMime,
    );
  }

  Future<AiResponse> planTrip(
    Session session,
    String district,
    int days,
    List<String> interests,
  ) async {
    final safeDays = days.clamp(1, 5);
    final selectedInterests =
        interests.isEmpty ? 'Top sights & culture' : interests.join(', ');

    final prompt = '''
You are a helpful Telangana travel planner.

Create a practical $safeDays-day trip itinerary for ${district.trim()} district, Telangana, India.
Traveler interests: $selectedInterests.

Format the output clearly in simple English with these headings:
- OVERVIEW
- DAY-BY-DAY PLAN (Morning, Afternoon, Evening with realistic timings)
- LOCAL FOOD TO TRY
- GETTING AROUND & BUDGET TIPS
- SAFETY TIPS (including evening lighting, safe transport, and noting 112 / 181 / SHE Teams)

Keep advice realistic and do not invent fictional places.
''';

    return _generate(session, prompt: prompt);
  }

  Future<AiResponse> _generate(
    Session session, {
    required String prompt,
    String? imageBase64,
    String? mimeType,
  }) async {
    final geminiKey = session.passwords['geminiApiKey']?.trim();
    final anthropicKey = session.passwords['anthropicApiKey']?.trim();
    final geminiModel =
        session.passwords['geminiModel']?.trim().isNotEmpty == true
            ? session.passwords['geminiModel']!.trim()
            : _defaultGeminiModel;
    final claudeModel =
        session.passwords['anthropicModel']?.trim().isNotEmpty == true
            ? session.passwords['anthropicModel']!.trim()
            : _defaultClaudeModel;

    if ((geminiKey == null || geminiKey.isEmpty) &&
        (anthropicKey == null || anthropicKey.isEmpty)) {
      throw Exception(
        'No AI API key configured on the server. '
        'Add geminiApiKey or anthropicApiKey in config/passwords.yaml '
        'or via "serverpod cloud password set".',
      );
    }

    Object? lastError;

    // 1. Prefer Claude if configured and Gemini is absent, or fall back to Claude
    //    when Gemini is overloaded.
    if (geminiKey != null && geminiKey.isNotEmpty) {
      for (final model in [
        geminiModel,
        if (geminiModel != _fallbackGeminiModel) _fallbackGeminiModel,
      ]) {
        try {
          final text = await _callGemini(
            apiKey: geminiKey,
            model: model,
            prompt: prompt,
            imageBase64: imageBase64,
            mimeType: mimeType,
          );
          return AiResponse(text: text, modelUsed: model, provider: 'Gemini');
        } catch (e) {
          lastError = e;
          session.log('Gemini model $model failed: $e', level: LogLevel.warning);
        }
      }
    }

    if (anthropicKey != null && anthropicKey.isNotEmpty) {
      try {
        final text = await _callClaude(
          apiKey: anthropicKey,
          model: claudeModel,
          prompt: prompt,
          imageBase64: imageBase64,
          mimeType: mimeType,
        );
        return AiResponse(
          text: text,
          modelUsed: claudeModel,
          provider: 'Claude',
        );
      } catch (e) {
        lastError = e;
        session.log('Claude model $claudeModel failed: $e',
            level: LogLevel.warning);
      }
    }

    throw Exception('AI request failed: $lastError');
  }

  Future<String> _callGemini({
    required String apiKey,
    required String model,
    required String prompt,
    String? imageBase64,
    String? mimeType,
  }) async {
    final uri = Uri.parse(
      'https://generativelanguage.googleapis.com/v1beta/models/$model:generateContent',
    );
    final parts = <Map<String, dynamic>>[
      {'text': prompt},
      if (imageBase64 != null && mimeType != null)
        {
          'inline_data': {
            'mime_type': mimeType,
            'data': imageBase64,
          },
        },
    ];

    final response = await http
        .post(
          uri,
          headers: {
            'Content-Type': 'application/json',
            'x-goog-api-key': apiKey,
          },
          body: jsonEncode({
            'contents': [
              {'parts': parts},
            ],
          }),
        )
        .timeout(const Duration(seconds: 25));

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Gemini HTTP ${response.statusCode}: ${response.body}');
    }

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    final candidates = decoded['candidates'] as List<dynamic>? ?? [];
    if (candidates.isEmpty) {
      throw Exception('Gemini returned no candidates.');
    }
    final content =
        (candidates.first as Map<String, dynamic>)['content']
            as Map<String, dynamic>?;
    final outParts = content?['parts'] as List<dynamic>? ?? [];
    final text = outParts
        .map((p) => (p as Map<String, dynamic>)['text'] as String? ?? '')
        .join('\n')
        .trim();
    if (text.isEmpty) {
      throw Exception('Gemini returned an empty response.');
    }
    return text;
  }

  Future<String> _callClaude({
    required String apiKey,
    required String model,
    required String prompt,
    String? imageBase64,
    String? mimeType,
  }) async {
    final uri = Uri.parse('https://api.anthropic.com/v1/messages');
    final content = <Map<String, dynamic>>[
      if (imageBase64 != null && mimeType != null)
        {
          'type': 'image',
          'source': {
            'type': 'base64',
            'media_type': mimeType,
            'data': imageBase64,
          },
        },
      {'type': 'text', 'text': prompt},
    ];

    final response = await http
        .post(
          uri,
          headers: {
            'Content-Type': 'application/json',
            'x-api-key': apiKey,
            'anthropic-version': '2023-06-01',
          },
          body: jsonEncode({
            'model': model,
            'max_tokens': 1500,
            'messages': [
              {'role': 'user', 'content': content},
            ],
          }),
        )
        .timeout(const Duration(seconds: 30));

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Claude HTTP ${response.statusCode}: ${response.body}');
    }

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    final blocks = decoded['content'] as List<dynamic>? ?? [];
    final text = blocks
        .where((b) => (b as Map<String, dynamic>)['type'] == 'text')
        .map((b) => (b as Map<String, dynamic>)['text'] as String? ?? '')
        .join('\n')
        .trim();
    if (text.isEmpty) {
      throw Exception('Claude returned an empty response.');
    }
    return text;
  }
}
