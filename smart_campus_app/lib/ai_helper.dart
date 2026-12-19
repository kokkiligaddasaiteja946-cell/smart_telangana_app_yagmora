import 'package:firebase_ai/firebase_ai.dart';

/// Shared helper for calling Gemini via Firebase AI Logic with automatic
/// retry and fallback to a lighter Flash model when the API is overloaded.
class GeminiAiHelper {
  static const String primaryModel = String.fromEnvironment(
    'GEMINI_MODEL',
    defaultValue: 'gemini-3.8-flash',
  );

  static const String fallbackModel = 'gemini-3.5-flash-lite';

  static bool _isTransientError(Object error) {
    final msg = error.toString().toLowerCase();
    return msg.contains('overload') ||
        msg.contains('unavailable') ||
        msg.contains('503') ||
        msg.contains('429') ||
        msg.contains('resource_exhausted') ||
        msg.contains('try again');
  }

  /// Sends [contents] to Gemini, retrying once on transient overload errors
  /// and falling back to [fallbackModel] if needed.
  static Future<({String text, String modelUsed})> generateWithFallback(
    List<Content> contents, {
    void Function(String status)? onStatus,
  }) async {
    final modelsToTry = <String>[
      primaryModel,
      if (primaryModel != fallbackModel) fallbackModel,
    ];

    Object? lastError;

    for (var mIndex = 0; mIndex < modelsToTry.length; mIndex++) {
      final modelName = modelsToTry[mIndex];
      final maxAttempts = mIndex == 0 ? 2 : 1;

      for (var attempt = 1; attempt <= maxAttempts; attempt++) {
        try {
          if (attempt > 1) {
            onStatus?.call('Server busy — retrying with $modelName...');
            await Future<void>.delayed(const Duration(seconds: 2));
          } else if (mIndex > 0) {
            onStatus?.call('Switching to $modelName for faster response...');
          } else {
            onStatus?.call('Analyzing with $modelName...');
          }

          final model = FirebaseAI.googleAI().generativeModel(
            model: modelName,
          );
          final response = await model.generateContent(contents);
          final text = response.text?.trim();
          if (text != null && text.isNotEmpty) {
            return (text: text, modelUsed: modelName);
          }

          return (
            text: 'AI could not generate a response. Please try again.',
            modelUsed: modelName,
          );
        } catch (e) {
          lastError = e;
          if (!_isTransientError(e)) rethrow;
        }
      }
    }

    throw Exception(
      'Gemini is temporarily overloaded across available models. '
      'Please try again in a moment. ($lastError)',
    );
  }
}
