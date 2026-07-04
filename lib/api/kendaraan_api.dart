import 'dart:convert';

import 'package:http/http.dart' as http;

import 'api.dart';

class KendaraanApi {

  

  static Future<List<dynamic>> getKendaraan() async {

    final response = await http.get(
      Uri.parse(Api.kendaraanRead),
    );

    if (response.statusCode == 200) {

      final json = jsonDecode(response.body);

      return json["data"];

    }

    return [];

  }

  

  static Future<bool> insertKendaraan({

    required String nama,
    required String merk,
    required String plat,
    required String tahun,

  }) async {

    final response = await http.post(

      Uri.parse(Api.kendaraanInsert),

      body: {

        "nama": nama,

        "merk": merk,

        "plat": plat,

        "tahun": tahun,

      },

    );

    final json = jsonDecode(response.body);

    return json["success"];

  }

  

  static Future<bool> updateKendaraan({

    required String id,

    required String nama,

    required String merk,

    required String plat,

    required String tahun,

  }) async {

    final response = await http.post(

      Uri.parse(Api.kendaraanUpdate),

      body: {

        "id": id,

        "nama": nama,

        "merk": merk,

        "plat": plat,

        "tahun": tahun,

      },

    );

    final json = jsonDecode(response.body);

    return json["success"];

  }

  
  static Future<bool> deleteKendaraan(

    String id,

  ) async {

    final response = await http.post(

      Uri.parse(Api.kendaraanDelete),

      body: {

        "id": id,

      },

    );

    final json = jsonDecode(response.body);

    return json["success"];

  }

}