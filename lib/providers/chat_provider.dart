import 'package:flutter/material.dart';
import '../models/chat_model.dart';
import '../services/api_service.dart';

class ChatProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  List<ChatModel> messages = [];
  bool isLoading = false;

  List<String> questions = [];
  int currentQuestionIndex = 0;

  Future<void> startLearning(String topic) async {
    isLoading = true;
    messages.clear();
    currentQuestionIndex = 0; 
    notifyListeners();

    try {
      final data = await _apiService.fetchLearningData(topic);

      messages.add(ChatModel(
        message: data['explanation'] ?? "No explanation available",
        isUser: false,
      ));

      questions = List<String>.from(data['questions'] ?? []);

      if (questions.isNotEmpty) {
        messages.add(ChatModel(
          message: questions[0],
          isUser: false,
        ));
      } else {
        messages.add(ChatModel(
          message: "No questions available for this topic.",
          isUser: false,
        ));
      }
    } catch (e) {
      messages.add(ChatModel(
        message: " Error: $e",
        isUser: false,
      ));
    }

    isLoading = false;
    notifyListeners();
  }

  void sendAnswer(String answer) {
    messages.add(ChatModel(message: answer, isUser: true));

    if (questions.isEmpty) {
      messages.add(ChatModel(
        message: "No questions found.",
        isUser: false,
      ));
    }

    else if (currentQuestionIndex < questions.length - 1) {
      currentQuestionIndex++;

      messages.add(ChatModel(
        message: questions[currentQuestionIndex],
        isUser: false,
      ));
    }

    else {
      messages.add(ChatModel(
        message: "Great job! You've completed this topic.",
        isUser: false,
      ));
    }

    notifyListeners();
  }
}