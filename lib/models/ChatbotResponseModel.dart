// To parse this JSON data, do
//
//     final chatbotResponse = chatbotResponseFromJson(jsonString);

import 'dart:convert';

ChatbotResponse chatbotResponseFromJson(String str) =>
    ChatbotResponse.fromJson(json.decode(str));

String chatbotResponseToJson(ChatbotResponse data) =>
    json.encode(data.toJson());

class ChatbotResponse {
  String response;

  ChatbotResponse({
    required this.response,
  });

  factory ChatbotResponse.fromJson(Map<String, dynamic> json) =>
      ChatbotResponse(
        response: json["response"],
      );

  Map<String, dynamic> toJson() => {
        "response": response,
      };
}

