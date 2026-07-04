import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api.dart';

class AuthApi {

  // ==========================
  // REGISTER
  // ==========================

  static Future<Map<String, dynamic>> register({

    required String nama,
    required String username,
    required String password,

  }) async {

    try {

      final response = await http.post(

        Uri.parse(Api.register),

        body: {

          "nama": nama.trim(),

          "username": username.trim(),

          "password": password,

          "role": "admin",

        },

      );

      if (response.statusCode == 200) {

        return jsonDecode(response.body);

      }

      return {

        "success": false,

        "message": "Server Error"

      };

    } catch (e) {

      return {

        "success": false,

        "message": e.toString()

      };

    }

  }

  // ==========================
  // LOGIN
  // ==========================

  static Future<Map<String, dynamic>> login({

    required String username,
    required String password,

  }) async {

    try {

      final response = await http.post(

        Uri.parse(Api.login),

        body: {

          "username": username.trim(),

          "password": password,

        },

      );

      if (response.statusCode == 200) {

        return jsonDecode(response.body);

      }

      return {

        "success": false,

        "message": "Server Error"

      };

    } catch (e) {

      return {

        "success": false,

        "message": e.toString()

      };

    }

  }

}
