import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../config/api_config.dart';

class ProductService {
  static Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  static Future<Map<String, dynamic>> getProducts() async {
    final token = await _getToken();
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/products'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> createProduct({
    required String name,
    required int price,
    required int stock,
    required int categoryId,
    String? description,
    String? imagePath,
    List<int>? imageBytes,
    String? imageFilename,
  }) async {
    final token = await _getToken();

    var request = http.MultipartRequest(
      'POST',
      Uri.parse('${ApiConfig.baseUrl}/products'),
    );

    request.headers['Authorization'] = 'Bearer $token';
    request.fields['name'] = name;
    request.fields['price'] = price.toString();
    request.fields['stock'] = stock.toString();
    request.fields['category_id'] = categoryId.toString();
    request.fields['description'] = description ?? '';

    //Image opsional — kalau mau upload, tambahkan:
    //request.files.add(await http.MultipartFile.fromPath('image', filePath));
    // if (imagePath != null) {
    //   request.files.add(await http.MultipartFile.fromPath('image', imagePath));
    // }

    //upload gambar dari bytes (bisa web & mobile)
    if (imageBytes != null && imageFilename != null) {
      request.files.add(
        http.MultipartFile.fromBytes(
          'image',
          imageBytes,
          filename: imageFilename,
        ),
      );
    }

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> updateProduct({
    required int id,
    required String name,
    required int price,
    required int stock,
    required int categoryId,
    String? description,
  }) async {
    final token = await _getToken();
    final response = await http.put(
      Uri.parse('${ApiConfig.baseUrl}/products/$id'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'name': name,
        'price': price,
        'stock': stock,
        'category_id': categoryId,
        'description': description ?? '',
      }),
    );
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> deleteProduct(int id) async {
    final token = await _getToken();
    final response = await http.delete(
      Uri.parse('${ApiConfig.baseUrl}/products/$id'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );
    return jsonDecode(response.body);
  }
}
