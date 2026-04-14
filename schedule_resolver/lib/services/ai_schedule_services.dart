import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/task_model.dart';
import '../models/schedule_analysis.dart';

class AIScheduleService {
  // ⚠️ PASTE YOUR GROQ API KEY HERE (starts with gsk_)
  static const String apiKey = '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';

  Future<ScheduleAnalysis> analyzeSchedule(List<TaskModel> tasks) async {
    try {
      if (tasks.isEmpty) {
        throw Exception('No tasks to analyze. Please add tasks first.');
      }

      final prompt = _buildAnalysisPrompt(tasks);

      final response = await http.post(
        Uri.parse('https://api.groq.com/openai/v1/chat/completions'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $apiKey',
        },
        body: jsonEncode({
          'model': 'llama-3.3-70b-versatile',
          'messages': [
            {
              'role': 'system',
              'content': 'You are an expert AI scheduling assistant. Return ONLY valid JSON, no markdown or explanations.'
            },
            {'role': 'user', 'content': prompt}
          ],
          'temperature': 0.7,
          'max_tokens': 2048,
          'response_format': {'type': 'json_object'},
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        // Check if response has valid structure
        if (data['choices'] == null ||
            data['choices'].isEmpty ||
            data['choices'][0]['message'] == null ||
            data['choices'][0]['message']['content'] == null) {
          throw Exception('Invalid API response structure');
        }

        final content = data['choices'][0]['message']['content'] as String;

        // Clean JSON response
        String jsonContent = content
            .replaceAll('```json', '')
            .replaceAll('```', '')
            .trim();

        final analysisData = jsonDecode(jsonContent);
        return _parseAIResponse(analysisData, tasks);
      } else {
        final errorBody = response.body.isNotEmpty ? response.body : 'Unknown error';
        throw Exception('Groq API Error (${response.statusCode}): $errorBody');
      }
    } on FormatException catch (e) {
      throw Exception('Failed to parse AI response: ${e.message}');
    } catch (e) {
      throw Exception('AI Analysis Error: $e');
    }
  }

  String _buildAnalysisPrompt(List<TaskModel> tasks) {
    final tasksList = tasks.map((task) {
      return '- ${task.title} (Priority: ${task.priority.toUpperCase()}, Duration: ${task.durationMinutes} min)';
    }).join('\n');

    return '''
You are an AI scheduling assistant. Analyze these tasks:

$tasksList

Return ONLY valid JSON in this exact format (no markdown, no explanations):

{
  "recommendations": [
    "Prioritize high-importance tasks in the morning",
    "Take breaks between tasks",
    "Schedule difficult tasks during peak hours"
  ],
  "insights": {
    "totalTasks": ${tasks.length},
    "totalHours": ${(tasks.fold<int>(0, (sum, t) => sum + t.durationMinutes) / 60).toStringAsFixed(1)},
    "productivityScore": "85%"
  },
  "overallScore": "B",
  "optimizedSchedule": []
}
''';
  }

  ScheduleAnalysis _parseAIResponse(Map<String, dynamic> data, List<TaskModel> tasks) {
    // Safe parsing with null checks
    final recommendationsData = data['recommendations'];
    List<String> recommendations = [];
    if (recommendationsData is List) {
      recommendations = recommendationsData
          .where((r) => r != null)
          .map((r) => r.toString())
          .toList();
    }

    final insightsData = data['insights'];
    Map<String, dynamic> insights = {};
    if (insightsData is Map<String, dynamic>) {
      insights = insightsData;
    }

    // Get overall score with default value
    String overallScore = 'B';
    if (data['overallScore'] != null && data['overallScore'] is String) {
      overallScore = data['overallScore'];
    }

    // Parse optimized schedule
    List<TimeSlot> optimizedSchedule = [];
    final scheduleData = data['optimizedSchedule'];
    if (scheduleData is List) {
      optimizedSchedule = scheduleData
          .where((slot) => slot != null)
          .map((slot) => TimeSlot.fromJson(slot))
          .toList();
    }

    return ScheduleAnalysis(
      analysisId: DateTime.now().millisecondsSinceEpoch.toString(),
      createdAt: DateTime.now(),
      recommendations: recommendations,
      insights: insights,
      overallScore: overallScore,
      optimizedSchedule: optimizedSchedule,
    );
  }
}