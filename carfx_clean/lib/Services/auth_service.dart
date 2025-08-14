import 'dart:convert';
import 'package:http/http.dart' as http;

class GoogleUserResult {
  final int statusCode;
  final String username;
  final String email;

  GoogleUserResult({
    required this.statusCode,
    required this.username,
    required this.email,
  });
}

class AuthService {
  final String baseUrl = "http://10.176.218.62:3000";

  Future<int> login({
    required String username,
    required String password,
  }) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/api/login"),
        body: jsonEncode({"username": username, "password": password}),
        headers: {'Content-Type': 'application/json'},
      );
      return response.statusCode;
    } catch (e) {
      print("Login Error: $e");
      return 500;
    }
  }

  Future<int> signUp({
    required String firstName,
    required String lastName,
    required String email,
    required String phoneNumber,
    required String username,
    required String password,
    required String confirmPassword,
  }) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/api/signup"),
        body: jsonEncode({
          'firstName': firstName,
          'lastName': lastName,
          'email': email,
          'phoneNumber': phoneNumber,
          'username': username,
          'password': password,
          'confirmPassword': confirmPassword,
        }),
        headers: {'Content-Type': 'application/json'},
      );
      return response.statusCode;
    } catch (e) {
      print("Signup Error: $e");
      return 500;
    }
  }

  Future<GoogleUserResult> googleLogin({required String idToken}) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/api/google-login"),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'idToken': idToken}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return GoogleUserResult(
          statusCode: 200,
          username: data["username"] ?? "",
          email: data["email"] ?? "",
        );
      } else {
        print("Google login backend error: ${response.body}");
        return GoogleUserResult(statusCode: response.statusCode, username: "", email: "");
      }
    } catch (e) {
      print("Google Login Exception: $e");
      return GoogleUserResult(statusCode: 500, username: "", email: "");
    }
  }

  Future<int> sendOtp({required String email}) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/api/send-otp"),
        body: jsonEncode({'email': email}),
        headers: {'Content-Type': 'application/json'},
      );
      return response.statusCode;
    } catch (e) {
      print("Send OTP Error: $e");
      return 500;
    }
  }

  Future<int> verifyOtp({required String email, required String otp}) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/api/verify-otp"),
        body: jsonEncode({'email': email, 'otp': otp}),
        headers: {'Content-Type': 'application/json'},
      );
      return response.statusCode;
    } catch (e) {
      print("Verify OTP Error: $e");
      return 500;
    }
  }

  Future<int> regenerateOtp({required String email}) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/api/regenerate-otp"),
        body: jsonEncode({'email': email}),
        headers: {'Content-Type': 'application/json'},
      );
      return response.statusCode;
    } catch (e) {
      print("Regenerate OTP Error: $e");
      return 500;
    }
  }

  Future<int> changePassword({
    required String email,
    required String password,
    required String confirmPassword,
  }) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/api/changePassword"),
        body: jsonEncode({
          'email': email,
          'password': password,
          'confirmPassword': confirmPassword,
        }),
        headers: {'Content-Type': 'application/json'},
      );
      return response.statusCode;
    } catch (e) {
      print("Change Password Error: $e");
      return 500;
    }
  }
}
