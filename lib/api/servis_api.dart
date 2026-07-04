import 'dart:convert';

import 'package:http/http.dart' as http;

import 'api.dart';

class ServisApi {
  // ============================
  // READ
  // ============================

  static Future<List<dynamic>> getServis() async {
    try {
      final response = await http.get(
        Uri.parse(Api.servisRead),
      );

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);

        if (json["success"] == true) {
          return json["data"];
        }
      }

      return [];
    } catch (e) {
      return [];
    }
  }

  // ============================
  // INSERT
  // ============================

  static Future<bool> insertServis({
    required String kendaraanId,
    required String jenisServis,
    required String tanggal,
    required String biaya,
  }) async {
    try {
      final response = await http.post(
        Uri.parse(Api.servisInsert),
        body: {
          "kendaraan_id": kendaraanId.trim(),
          "jenis_servis": jenisServis.trim(),
          "tanggal": tanggal.trim(),

          // pastikan hanya angka
          "biaya": biaya
              .replaceAll("Rp", "")
              .replaceAll(".", "")
              .replaceAll(",", "")
              .replaceAll(" ", "")
              .trim(),
        },
      );

      if (response.statusCode != 200) {
        return false;
      }

      final json = jsonDecode(response.body);

      return json["success"] == true;
    } catch (e) {
      return false;
    }
  }

  // ============================
  // DELETE
  // ============================

  static Future<bool> deleteServis(
    String id,
  ) async {
    try {
      final response = await http.post(
        Uri.parse(Api.servisDelete),
        body: {
          "id": id,
        },
      );

      if (response.statusCode != 200) {
        return false;
      }

      final json = jsonDecode(response.body);

      return json["success"] == true;
    } catch (e) {
      return false;
    }
  }

  // ============================
  // STATISTIK
  // ============================

  static Future<Map<String, dynamic>>
      getStatistik() async {
    try {
      final response = await http.get(
        Uri.parse(Api.servisStatistik),
      );

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);

        if (json["success"] == true) {
          return json["data"];
        }
      }

      return {};
    } catch (e) {
      return {};
    }
  }
}