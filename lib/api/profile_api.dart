import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:freshclean/constants/api_constants.dart';

class ProfileApi {
  static Future<Map<String, dynamic>> getUserProfile(String userId) async {
    final url = Uri.parse(ApiConstants.profileEndpoint);

    try {
      final response = await http.post(
        url,
        body: {
          "user_id": userId,
        },
      );

      return jsonDecode(response.body);
    } catch (e) {
      return {
        "success": false,
        "message": "Network error: $e",
      };
    }
  }

  static Future<Map<String, dynamic>> changePassword(String userId, String oldPassword, String newPassword) async {
    final url = Uri.parse(ApiConstants.changePasswordEndpoint);

    try {
      final response = await http.post(
        url,
        body: {
          "user_id": userId,
          "old_password": oldPassword,
          "new_password": newPassword,
        },
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {
        "status": "error",
        "message": "Network error: $e",
      };
    }
  }
}
