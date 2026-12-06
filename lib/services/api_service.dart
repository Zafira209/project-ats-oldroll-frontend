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

  // HEADER
  static Map<String, String> get headers {
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  // GET
  static Future<Map<String, dynamic>> get(String endpoint) async {
    final response = await http.get(
      Uri.parse('$baseUrl$endpoint'),
      headers: headers,
    );

    final result = jsonDecode(response.body);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return Map<String, dynamic>.from(result);
    }

    throw Exception(result['message'] ?? 'Request gagal');
  }

  // POST
  static Future<Map<String, dynamic>> post(
    String endpoint,
    Map<String, dynamic> body,
  ) async {
    final response = await http.post(
      Uri.parse('$baseUrl$endpoint'),
      headers: headers,
      body: jsonEncode(body),
    );

    final result = jsonDecode(response.body);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return Map<String, dynamic>.from(result);
    }

    throw Exception(result['message'] ?? 'Request gagal');
  }

  // PUT
  static Future<Map<String, dynamic>> put(
    String endpoint,
    Map<String, dynamic> body,
  ) async {
    final response = await http.put(
      Uri.parse('$baseUrl$endpoint'),
      headers: headers,
      body: jsonEncode(body),
    );

    final result = jsonDecode(response.body);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return Map<String, dynamic>.from(result);
    }

    throw Exception(result['message'] ?? 'Request gagal');
  }

  // DELETE
  static Future<Map<String, dynamic>> delete(String endpoint) async {
    final response = await http.delete(
      Uri.parse('$baseUrl$endpoint'),
      headers: headers,
    );

    final result = jsonDecode(response.body);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return Map<String, dynamic>.from(result);
    }

    throw Exception(result['message'] ?? 'Request gagal');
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

    token = result['token']?.toString();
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
    final uri = Uri.parse('$baseUrl/api/orders/$idOrder/payment-proof');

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

    final response = await request.send();
    final responseBody = await response.stream.bytesToString();

    final result = jsonDecode(responseBody);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return Map<String, dynamic>.from(result);
    }

    throw Exception(result['message'] ?? 'Upload bukti pembayaran gagal');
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
