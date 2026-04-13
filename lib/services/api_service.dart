import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';

class ApiService {
  final String? apiKey = dotenv.env['OPENAI_API_KEY'];

  Future<Map<String, dynamic>> fetchLearningData(String topic) async {
    if (apiKey == null || apiKey!.isEmpty) {
      return _mockResponse(topic, "API key missing");
    }

    try {
      final url =
          Uri.parse("https://api.openai.com/v1/chat/completions");

      final response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $apiKey",
        },
        body: jsonEncode({
          "model": "gpt-4o-mini",
          "messages": [
            {
              "role": "system",
              "content":
                  "You are a teacher. Always return ONLY valid JSON with keys: explanation, questions, answers, feedback."
            },
            {
              "role": "user",
              "content":
                  "Teach me about $topic. Give simple explanation, 2 questions, answers, and feedback in JSON format."
            }
          ],
          "temperature": 0.7
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final content =
            data['choices'][0]['message']['content'];

        final start = content.indexOf('{');
        final end = content.lastIndexOf('}');
        final jsonString = content.substring(start, end + 1);

        return jsonDecode(jsonString);
      }

      else {
        final errorData = jsonDecode(response.body);

        final errorMessage =
            errorData['error']?['message'] ?? "Unknown error";

        if (errorMessage.contains("quota")) {
          return _mockResponse(topic, "Quota exceeded");
        }

        throw Exception("API Error: $errorMessage");
      }
    } catch (e) {
      return _mockResponse(topic, "Error: $e");
    }
  }

  Map<String, dynamic> _mockResponse(String topic, String reason) {
    return {
      "explanation":
          "$topic is explained in a simple way. (Fallback used: $reason)",
      "questions": [
        "What is $topic?",
        "Why is $topic important?"
      ],
      "answers": [],
      "feedback":
          "Good try! This is fallback response because API is unavailable."
    };
  }
}