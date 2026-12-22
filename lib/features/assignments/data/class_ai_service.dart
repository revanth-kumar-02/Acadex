import 'package:acadex/core/config/supabase_config.dart';
import 'package:acadex/core/errors/app_exception.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

enum ClassAiAction {
  explain('explain', 'Explain Assignment'),
  solution('solution', 'Generate Solution'),
  code('code', 'Show Code Example'),
  steps('steps', 'Break Into Steps');

  const ClassAiAction(this.key, this.label);
  final String key;
  final String label;
}

class ClassAiResponse {
  const ClassAiResponse({
    required this.answer,
    required this.action,
    required this.model,
    required this.latencyMs,
  });

  final String answer;
  final ClassAiAction action;
  final String model;
  final int latencyMs;
}

class ClassAiService {
  Future<ClassAiResponse> generate({
    required String assignmentId,
    required ClassAiAction action,
  }) async {
    if (!SupabaseConfig.isConfigured) {
      throw const AppException('Supabase is not configured yet.');
    }
    try {
      final response = await Supabase.instance.client.functions
          .invoke(
            'class-ai',
            body: {'assignmentId': assignmentId, 'action': action.key},
          )
          .timeout(const Duration(seconds: 30));

      final data = response.data;
      if (data is Map && data['error'] is String) {
        throw AppException(data['error'] as String);
      }
      if (data is! Map || data['answer'] is! String) {
        throw const AppException('Unexpected AI response. Please try again.');
      }
      return ClassAiResponse(
        answer: (data['answer'] as String).trim(),
        action: action,
        model: (data['model'] as String?) ?? 'groq',
        latencyMs: (data['latencyMs'] as num?)?.toInt() ?? 0,
      );
    } on FunctionException catch (e) {
      final details = e.details;
      if (details is Map && details['error'] is String) {
        throw AppException(details['error'] as String);
      }
      throw const AppException(
        'Class AI is temporarily unavailable. Please try again.',
      );
    } catch (e) {
      if (e is AppException) rethrow;
      throw const AppException(
        'Unable to reach Class AI. Check your connection and retry.',
      );
    }
  }
}

final classAiServiceProvider = Provider<ClassAiService>((ref) {
  return ClassAiService();
});
