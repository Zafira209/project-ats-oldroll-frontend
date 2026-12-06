
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:image_picker/image_picker.dart';

class ApiService {
  static const String baseUrl =
      'https://project-ats-oldroll-backend.vercel.app';

  static String? token;
  static String? role;
  static String? nama;
  static String? email;

  static const Duration requestTimeout = Duration(seconds: 30);

  // HEADER
  static Map<String, String> get headers {
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  // MEMBACA RESPONSE
  static Map<String, dynamic> parseResponse(String body) {
    try {
      final decoded = jsonDecode(body);

      if (decoded is Map<String, dynamic>) {
        return decoded;
      }

      return {'message': 'Format response server tidak valid'};
    } catch (_) {
      return {
        'message': 'Server mengirim response yang tidak bisa dibaca',
      };
    }
  }

  // GET
  static Future<Map<String, dynamic>> get(String endpoint) async {
    try {
      final response = await http
          .get(
            Uri.parse('$baseUrl$endpoint'),
            headers: headers,
          )
          .timeout(requestTimeout);

      final result = parseResponse(response.body);

      if (response.statusCode >= 200 &&
          response.statusCode < 300) {
        return result;
      }

      throw Exception(
        result['message'] ?? 'Request gagal (${response.statusCode})',
      );
    } catch (e) {
      throw Exception('GET gagal: $e');
    }
  }

  // POST
  static Future<Map<String, dynamic>> post(
    String endpoint,
    Map<String, dynamic> body,
  ) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl$endpoint'),
            headers: headers,
            body: jsonEncode(body),
          )
          .timeout(requestTimeout);

      final result = parseResponse(response.body);

      if (response.statusCode >= 200 &&
          response.statusCode < 300) {
        return result;
      }

      throw Exception(
        result['message'] ?? 'Request gagal (${response.statusCode})',
      );
    } catch (e) {
      throw Exception('POST gagal: $e');
    }
  }

  // PUT
  static Future<Map<String, dynamic>> put(
    String endpoint,
    Map<String, dynamic> body,
  ) async {
    try {
      final response = await http
          .put(
            Uri.parse('$baseUrl$endpoint'),
            headers: headers,
            body: jsonEncode(body),
          )
          .timeout(requestTimeout);

      final result = parseResponse(response.body);

      if (response.statusCode >= 200 &&
          response.statusCode < 300) {
        return result;
      }

      throw Exception(
        result['message'] ?? 'Request gagal (${response.statusCode})',
      );
    } catch (e) {
      throw Exception('PUT gagal: $e');
    }
  }

  // DELETE
  static Future<Map<String, dynamic>> delete(String endpoint) async {
    try {
      final response = await http
          .delete(
            Uri.parse('$baseUrl$endpoint'),
            headers: headers,
          )
          .timeout(requestTimeout);

      final result = parseResponse(response.body);

      if (response.statusCode >= 200 &&
          response.statusCode < 300) {
        return result;
      }

      throw Exception(
        result['message'] ?? 'Request gagal (${response.statusCode})',
      );
    } catch (e) {
      throw Exception('DELETE gagal: $e');
    }
  }

  // REGISTER
  static Future<Map<String, dynamic>> register({
    required String namaUser,
    required String emailUser,
    required String password,
  }) async {
    return await post('/api/auth/register', {
      'nama': namaUser,
      'email': emailUser,
      'password': password,
    });
  }

  // LOGIN
  static Future<Map<String, dynamic>> login({
    required String emailUser,
    required String password,
  }) async {
    final result = await post('/api/auth/login', {
      'email': emailUser,
      'password': password,
    });

    final user = result['user'];

    if (result['token'] == null || user is! Map) {
      throw Exception('Format data login dari server tidak sesuai');
    }

    token = result['token'].toString();
    role = user['role']?.toString();
    nama = user['nama']?.toString();
    email = user['email']?.toString();

    await saveToken();

    return result;
  }

  // GET PRODUCTS
  static Future<Map<String, dynamic>> getProducts() async {
    return await get('/api/products');
  }

  // CREATE ORDER
  static Future<Map<String, dynamic>> createOrder({
    required String alamatPengiriman,
    required String metodePembayaran,
    required List<Map<String, dynamic>> items,
  }) async {
    return await post('/api/orders', {
      'alamat_pengiriman': alamatPengiriman,
      'metode_pembayaran': metodePembayaran,
      'items': items,
    });
  }

  // UPLOAD PAYMENT PROOF
  static Future<Map<String, dynamic>> uploadPaymentProof({
    required int idOrder,
    required XFile image,
  }) async {
    try {
      final uri = Uri.parse(
        '$baseUrl/api/orders/$idOrder/payment-proof',
      );

      final request = http.MultipartRequest('POST', uri);

      if (token != null) {
        request.headers['Authorization'] = 'Bearer $token';
      }

      request.files.add(
        await http.MultipartFile.fromBytes(
          'bukti_pembayaran',
          await image.readAsBytes(),
          filename: image.name,
        ),
      );

      final streamedResponse =
          await request.send().timeout(requestTimeout);

      final responseBody =
          await streamedResponse.stream.bytesToString();

      final result = parseResponse(responseBody);

      if (streamedResponse.statusCode >= 200 &&
          streamedResponse.statusCode < 300) {
        return result;
      }

      throw Exception(
        result['message'] ??
            'Upload gagal (${streamedResponse.statusCode})',
      );
    } catch (e) {
      throw Exception('Upload bukti pembayaran gagal: $e');
    }
  }

  // SAVE SESSION
  static Future<void> saveToken() async {
    final prefs = await SharedPreferences.getInstance();

    if (token != null) {
      await prefs.setString('token', token!);
    }

    if (role != null) {
      await prefs.setString('role', role!);
    }

    if (nama != null) {
      await prefs.setString('nama', nama!);
    }

    if (email != null) {
      await prefs.setString('email', email!);
    }
  }

  // LOAD SESSION
  static Future<void> loadToken() async {
    final prefs = await SharedPreferences.getInstance();

    token = prefs.getString('token');
    role = prefs.getString('role');
    nama = prefs.getString('nama');
    email = prefs.getString('email');
  }

  // LOGOUT
  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove('token');
    await prefs.remove('role');
    await prefs.remove('nama');
    await prefs.remove('email');

    token = null;
    role = null;
    nama = null;
    email = null;
  }
}
