import 'package:flutter/material.dart';

class QuestionModel {
  final String question;
  final Color color;

  QuestionModel({required this.question, required this.color});
}

final List<QuestionModel> questions = [
  QuestionModel(question: "What is your biggest fear?", color: Colors.blue),
  QuestionModel(question: "Dance for 30 seconds.", color: Colors.red),
  QuestionModel(question: "Who is your best friend?", color: Colors.green),
  QuestionModel(question: "Sing your favorite song.", color: Colors.orange),
  QuestionModel(question: "Tell your funniest memory.", color: Colors.purple),
  QuestionModel(question: "Do 10 jumping jacks.", color: Colors.teal),
  QuestionModel(question: "What is your dream company?", color: Colors.indigo),
  QuestionModel(question: "Act like a cat for 20 seconds.", color: Colors.pink),
];
