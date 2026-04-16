import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:freshclean/api/session_manager.dart';
import 'package:freshclean/constants/api_constants.dart';

class AuthApi {
  static Future<Map<String, dynamic>> login(String email, String password, {bool remember = false}) async {
    final url = Uri.parse(ApiConstants.loginEndpoint);

    try {
      final response = await http.post(
        url,
        body: {
          "email": email,
          "password": password,
          "remember": remember.toString(),
        },
      );

      if (response.body.isEmpty) {
        return {
          "success": false,
          "message": "Empty response from server. Please check your connection or try again later.",
        };
      }

      final responseData = jsonDecode(response.body);

      if (responseData['success'] == true && responseData['user'] != null) {
        await SessionManager.saveUser(responseData['user']);
      }

      return responseData;
    } on FormatException catch (e) {
      return {
        "success": false,
        "message": "Protocol error: Server returned an invalid format. Please contact support.",
        "debug": e.toString(),
      };
    } catch (e) {
      return {
        "success": false,
        "message": "Network error: $e",
      };
    }
  }

  static Future<Map<String, dynamic>> signup({
    required String fullname,
    required String phone,
    required String email,
    required String address,
    required String password,
    required String confirmPassword,
    String role = 'customer',
  }) async {
    final url = Uri.parse(ApiConstants.signupEndpoint);

    try {
      final response = await http.post(
        url,
        body: {
          "fullname": fullname,
          "phone": phone,
          "email": email,
          "address": address,
          "password": password,
          "confirm_password": confirmPassword,
          "role": role,
        },
      );

      if (response.body.isEmpty) {
        return {
          "success": false,
          "message": "Empty response from server during signup.",
        };
      }

      final responseData = jsonDecode(response.body);

      if (responseData['success'] == true && responseData['user'] != null) {
        await SessionManager.saveUser(responseData['user']);
      }

      return responseData;
    } on FormatException catch (e) {
      return {
        "success": false,
        "message": "Protocol error: Server returned an invalid format during signup.",
        "debug": e.toString(),
      };
    } catch (e) {
      return {
        "success": false,
        "message": "Network error: $e",
      };
    }
  }

  static Future<Map<String, dynamic>> forgotPassword(String email) async {
    final url = Uri.parse(ApiConstants.forgotPasswordEndpoint);

    try {
      final response = await http.post(
        url,
        body: {"email": email},
      );
      
      if (response.body.isEmpty) {
        return {
          "success": false,
          "message": "Empty response from server during password reset.",
        };
      }
      
      return jsonDecode(response.body);
    } on FormatException catch (e) {
      return {
        "success": false,
        "message": "Protocol error: Server returned an invalid format during password reset.",
        "debug": e.toString(),
      };
    } catch (e) {
      return {
        "success": false,
        "message": "Network error: $e",
      };
    }
  }
}
