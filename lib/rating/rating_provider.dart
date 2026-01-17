import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class RatingProvider extends ChangeNotifier {
  bool isLoading = false;

  final String baseUrl = 'http://your-api-url.com/api'; // ضع هنا رابط الباكيند

  Future<void> submitRating({
    required int bookingId,
    required int rating,
    String? comment,
  }) async {
    isLoading = true;
    notifyListeners();

    try {
      final response = await http.post(
        Uri.parse('$baseUrl/ratings/$bookingId'),
        headers: {
          'Content-Type': 'application/json',
          // 'Authorization': 'Bearer your_token', // إذا كنت تستخدم توكن
        },
        body: jsonEncode({'rating': rating, 'comment': comment}),
      );

      if (response.statusCode != 201) {
        final error = jsonDecode(response.body)['message'] ?? 'Failed';
        throw Exception(error);
      }
    } catch (e) {
      rethrow;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
