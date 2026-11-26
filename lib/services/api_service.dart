import 'dart:convert';
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;
import 'package:http/http.dart' as http;
import 'package:pos_mobile/models/category.dart';
import 'package:pos_mobile/models/home_product.dart';
import 'package:pos_mobile/models/product_response.dart';

class ApiService {
  // Change this to your Laravel computer IP
  static String get baseUrl {
    if (kIsWeb) {
      return 'http://127.0.0.1:8000/api';
    }

    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8000/api';
    }

    return 'http://127.0.0.1:8000/api';
  }

  static String imageUrl(String path) {
    final value = path.trim();

    if (value.isEmpty) {
      return '';
    }

    if (value.startsWith('assets/')) {
      return value;
    }

    final base = baseUrl.replaceFirst('/api', '');

    if (value.startsWith('http://') || value.startsWith('https://')) {
      return value;
    }

    final cleanPath = value.startsWith('/storage/')
        ? value
        : '/storage/${value.replaceFirst(RegExp(r'^storage/+'), '')}';

    return '$base$cleanPath';
  }

  // for emulator
  // http://10.0.2.2:8000/api

  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final url = Uri.parse('$baseUrl/login');

    // print('LOGIN URL: $url');
    // print('EMAIL: $email');

    final response = await http.post(
      url,
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({'email': email, 'password': password}),
    );

    // print('STATUS: ${response.statusCode}');
    // print('BODY: ${response.body}');

    final data = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return data;
    }

    throw Exception(data['message'] ?? 'Login failed');
  }

  static Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/register'),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'name': name,
        'email': email,
        'password': password,
        'password_confirmation': passwordConfirmation,
      }),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200 || response.statusCode == 201) {
      return data;
    }

    throw Exception(data['message'] ?? 'Registration failed');
  }

  static Future<Map<String, dynamic>> me({required String token}) async {
    final response = await http.get(
      Uri.parse('$baseUrl/me'),
      headers: {'Accept': 'application/json', 'Authorization': 'Bearer $token'},
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return data;
    }

    throw Exception(data['message'] ?? 'Failed to fetch user');
  }

  static Future<void> logout({required String token}) async {
    final response = await http.post(
      Uri.parse('$baseUrl/logout'),
      headers: {'Accept': 'application/json', 'Authorization': 'Bearer $token'},
    );

    if (response.statusCode != 200) {
      throw Exception('Logout failed');
    }
  }

  // GET CATEGORIES
  static Future<List<Category>> getCategories() async {
    final response = await http.get(
      Uri.parse('$baseUrl/categories'),
      headers: {'Accept': 'application/json'},
    );

    // print('CATEGORY STATUS: ${response.statusCode}');
    // print('CATEGORY RESPONSE: ${response.body}');

    final data = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return (data['data'] as List? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(Category.fromJson)
          .toList();
    }

    throw Exception(data['message'] ?? 'Failed to load categories');
  }

  // GET PRODUCTS
  static Future<ProductResponse> getProducts({
    String? search,
    int? categoryId,
  }) async {
    final queryParameters = <String, String>{};

    if (search != null && search.trim().isNotEmpty) {
      queryParameters['search'] = search.trim();
    }

    if (categoryId != null) {
      queryParameters['category_id'] = categoryId.toString();
    }

    final uri = Uri.parse(
      '$baseUrl/products',
    ).replace(queryParameters: queryParameters);

    final response = await http.get(
      uri,
      headers: {'Accept': 'application/json'},
    );

    // print('PRODUCT URL: $uri');
    // print('PRODUCT STATUS: ${response.statusCode}');
    // print('PRODUCT RESPONSE: ${response.body}');

    final data = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return ProductResponse.fromJson(data['data'] as Map<String, dynamic>);
    }

    throw Exception(data['message'] ?? 'Failed to load products');
  }

  // GET HOME PRODUCTS
  static Future<HomeProduct> getHomeProducts() async {
    final response = await http.get(
      Uri.parse('$baseUrl/products/home'),
      headers: {'Accept': 'application/json'},
    );

    // print('PRODUCT HOME STATUS: ${response.statusCode}');
    // print('PRODUCT HOME RESPONSE: ${response.body}');

    final data = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return HomeProduct.fromJson(data['data'] as Map<String, dynamic>);
    }

    throw Exception(data['message'] ?? 'Failed to load products');
  }
}
