import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../config/api_vonfig.dart';
import '../models/guitar.dart';
import '../models/order.dart';
import '../models/users.dart';

class ApiService {
  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  static Future<Map<String, String>> _authHeaders() async {
    final token = await getToken();
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  static Map<String, dynamic> _decodeProfileResponse(http.Response response) {
    final body = response.body.trim();
    if (body.isEmpty) {
      if (response.statusCode == 404) {
        throw Exception(
          'Endpoint profil belum ada di server. Deploy backend terbaru terlebih dahulu.',
        );
      }
      throw Exception(
        'Backend mengirim respons kosong (HTTP ${response.statusCode}).',
      );
    }

    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) {
        if (response.statusCode == 404 && decoded['message'] is! String) {
          throw Exception(
            'Endpoint profil belum ada di server. Deploy backend terbaru terlebih dahulu.',
          );
        }
        return decoded;
      }
    } on FormatException {
      if (response.statusCode == 404) {
        throw Exception(
          'Endpoint profil belum ada di server. Deploy backend terbaru terlebih dahulu.',
        );
      }
      throw Exception(
        'Respons backend bukan JSON (HTTP ${response.statusCode}).',
      );
    }
    throw Exception(
      'Format respons backend tidak dikenali (HTTP ${response.statusCode}).',
    );
  }

  // --- AUTH ---
  static Future<Map<String, dynamic>> login(
    String email,
    String password,
  ) async {
    final res = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );
    final data = jsonDecode(res.body);
    if (res.statusCode == 200) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('token', data['token']);
      await prefs.setString('role', data['role']);
      await prefs.setString('name', data['name']);
      await prefs.setString('email', email.trim());
      return {'success': true, 'role': data['role']};
    }
    return {'success': false, 'message': data['message'] ?? 'Login gagal'};
  }

  static Future<Map<String, dynamic>> register(
    String name,
    String email,
    String password,
  ) async {
    final res = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'name': name, 'email': email, 'password': password}),
    );
    final data = jsonDecode(res.body);
    return {
      'success': res.statusCode == 201,
      'message': data['message'] ?? 'Registrasi gagal',
    };
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }

  // --- GUITARS ---
  static Future<List<Guitar>> getGuitars({
    String? search,
    int? categoryId,
  }) async {
    final queryParams = <String, String>{};
    if (search != null && search.isNotEmpty) queryParams['search'] = search;
    if (categoryId != null && categoryId != 0)
      queryParams['category_id'] = categoryId.toString();

    final uri = Uri.parse(
      '${ApiConfig.baseUrl}/guitars',
    ).replace(queryParameters: queryParams);
    final res = await http.get(uri);

    if (res.statusCode == 200) {
      final List list = jsonDecode(res.body);
      return list.map((e) => Guitar.fromJson(e)).toList();
    }
    throw Exception('Gagal memuat katalog gitar (HTTP ${res.statusCode})');
  }

  static Future<bool> saveGuitar({
    int? id,
    required String name,
    required int categoryId,
    required String price,
    required String stock,
    required String description,
    File? imageFile,
  }) async {
    final token = await getToken();
    final isEdit = id != null;
    final uri = Uri.parse(
      isEdit
          ? '${ApiConfig.baseUrl}/guitars/$id'
          : '${ApiConfig.baseUrl}/guitars',
    );
    final request = http.MultipartRequest(isEdit ? 'PUT' : 'POST', uri);

    request.headers['Authorization'] = 'Bearer $token';
    request.fields['name'] = name;
    request.fields['category_id'] = categoryId.toString();
    request.fields['price'] = price;
    request.fields['stock'] = stock;
    request.fields['description'] = description;

    if (imageFile != null) {
      request.files.add(
        await http.MultipartFile.fromPath('image', imageFile.path),
      );
    }

    final streamed = await request.send();
    return streamed.statusCode == 200 || streamed.statusCode == 201;
  }

  static Future<bool> deleteGuitar(int id) async {
    final res = await http.delete(
      Uri.parse('${ApiConfig.baseUrl}/guitars/$id'),
      headers: await _authHeaders(),
    );
    return res.statusCode == 200;
  }

  // --- ORDERS ---
  static Future<Map<String, dynamic>> createOrder({
    required int guitarId,
    required int quantity,
    required String paymentMethod,
    required String address,
  }) async {
    final res = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/orders'),
      headers: await _authHeaders(),
      body: jsonEncode({
        'guitar_id': guitarId,
        'quantity': quantity,
        'payment_method': paymentMethod,
        'shipping_address': address,
      }),
    );
    final data = jsonDecode(res.body);
    return {
      'success': res.statusCode == 201,
      'message': data['message'] ?? 'Gagal memesan',
    };
  }

  static Future<List<OrderModel>> getMyOrders() async {
    final res = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/orders/my'),
      headers: await _authHeaders(),
    );
    if (res.statusCode == 200) {
      final List list = jsonDecode(res.body);
      return list.map((e) => OrderModel.fromJson(e)).toList();
    }
    throw Exception('Gagal memuat riwayat pesanan');
  }

  static Future<List<OrderModel>> getAllOrders() async {
    final res = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/orders'),
      headers: await _authHeaders(),
    );
    if (res.statusCode == 200) {
      final List list = jsonDecode(res.body);
      return list.map((e) => OrderModel.fromJson(e)).toList();
    }
    throw Exception('Gagal memuat semua pesanan');
  }

  static Future<bool> updateOrderStatus(int orderId, String status) async {
    final res = await http.put(
      Uri.parse('${ApiConfig.baseUrl}/orders/$orderId/status'),
      headers: await _authHeaders(),
      body: jsonEncode({'status': status}),
    );
    return res.statusCode == 200;
  }

  // --- USERS (ADMIN) ---
  static Future<List<UserModel>> getAllUsers() async {
    final res = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/users'),
      headers: await _authHeaders(),
    );
    if (res.statusCode == 200) {
      final List list = jsonDecode(res.body);
      return list.map((e) => UserModel.fromJson(e)).toList();
    }
    throw Exception('Gagal memuat daftar user');
  }

  static Future<UserModel> getProfile() async {
    final res = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/profile'),
      headers: await _authHeaders(),
    );
    final data = _decodeProfileResponse(res);
    if (res.statusCode == 200) {
      return UserModel.fromJson(data);
    }
    throw Exception(data['message'] ?? 'Gagal memuat profil');
  }

  static Future<UserModel> updateProfile({
    String? name,
    File? imageFile,
  }) async {
    final token = await getToken();
    if (token == null || token.isEmpty) {
      throw Exception('Sesi login tidak valid. Silakan login kembali.');
    }

    final request = http.MultipartRequest(
      'PUT',
      Uri.parse('${ApiConfig.baseUrl}/profile'),
    );
    request.headers['Authorization'] = 'Bearer $token';
    if (name != null && name.trim().isNotEmpty) {
      request.fields['name'] = name.trim();
    }
    if (imageFile != null) {
      request.files.add(
        await http.MultipartFile.fromPath('profile_image', imageFile.path),
      );
    }

    final response = await http.Response.fromStream(await request.send());
    final data = _decodeProfileResponse(response);
    if (response.statusCode == 200) {
      final profile = UserModel.fromJson(data);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('name', profile.name);
      return profile;
    }
    throw Exception(data['message'] ?? 'Gagal memperbarui profil');
  }
}
