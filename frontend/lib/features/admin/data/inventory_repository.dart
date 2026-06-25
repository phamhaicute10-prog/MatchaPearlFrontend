import 'dart:convert';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import '../../../core/api_config.dart';
import '../../../core/models.dart';

/// Repository xử lý toàn bộ HTTP calls cho trang Kho hàng (Products & Toppings).
class InventoryRepository {
  String get _baseUrl => ApiConfig.baseUrl;

  // ─── PRODUCTS ────────────────────────────────────────────

  Future<List<Product>> getProducts() async {
    final response = await http.get(Uri.parse('$_baseUrl/api/products'), headers: ApiConfig.headers);
    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return data.map((p) => Product.fromJson(p)).toList();
    }
    throw Exception('Lỗi tải sản phẩm: ${response.statusCode}');
  }

  Future<void> createProduct({
    required int categoryId,
    required String name,
    required String price,
    required String description,
    required int status,
    String? recipes,
    XFile? image,
  }) async {
    var request = http.MultipartRequest('POST', Uri.parse('$_baseUrl/api/products'));
    request.headers.addAll(ApiConfig.headers);
    request.fields['CategoryID'] = categoryId.toString();
    request.fields['ProductName'] = name;
    request.fields['Price'] = price;
    request.fields['Description'] = description;
    request.fields['Status'] = status.toString();
    if (recipes != null) request.fields['recipes'] = recipes;

    if (image != null) {
      request.files.add(http.MultipartFile.fromBytes('image', await image.readAsBytes(), filename: image.name));
    }

    final response = await request.send();
    if (response.statusCode != 201 && response.statusCode != 200) {
      final errorBody = await response.stream.bytesToString();
      throw Exception('Lỗi Server (${response.statusCode}): $errorBody');
    }
  }

  Future<void> updateProduct({
    required dynamic productId,
    required int categoryId,
    required String name,
    required String price,
    required String description,
    required int status,
    String? recipes,
    XFile? image,
  }) async {
    var request = http.MultipartRequest(
      'POST',
      Uri.parse('$_baseUrl/api/products/update/$productId'),
    );
    request.headers.addAll(ApiConfig.headers);
    request.fields['CategoryID'] = categoryId.toString();
    request.fields['ProductName'] = name;
    request.fields['Price'] = price;
    request.fields['Description'] = description;
    request.fields['Status'] = status.toString();
    if (recipes != null) request.fields['recipes'] = recipes;

    if (image != null) {
      request.files.add(http.MultipartFile.fromBytes('image', await image.readAsBytes(), filename: image.name));
    }

    final response = await request.send();
    if (response.statusCode != 201 && response.statusCode != 200) {
      final errorBody = await response.stream.bytesToString();
      throw Exception('Lỗi Server (${response.statusCode}): $errorBody');
    }
  }

  Future<void> deleteProduct(dynamic id) async {
    final response = await http.delete(Uri.parse('$_baseUrl/api/products/$id'), headers: ApiConfig.headers);
    if (response.statusCode != 200) {
      throw Exception('Lỗi khi xóa: ${response.statusCode}');
    }
  }

  // ─── TOPPINGS ────────────────────────────────────────────

  Future<List<Topping>> getToppings() async {
    final response = await http.get(Uri.parse('$_baseUrl/api/toppings'), headers: ApiConfig.headers);
    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return data.map((t) => Topping.fromJson(t)).toList();
    }
    throw Exception('Lỗi tải topping: ${response.statusCode}');
  }

  Future<void> createTopping({
    required String name,
    required String price,
    String? description,
    required int status,
    String? recipes,
    XFile? image,
    int userId = 2,
  }) async {
    var request = http.MultipartRequest('POST', Uri.parse('$_baseUrl/api/toppings'));
    request.headers.addAll(ApiConfig.headers);
    request.fields['ToppingName'] = name;
    request.fields['Price'] = price;
    request.fields['Description'] = description ?? '';
    request.fields['Status'] = status.toString();
    request.fields['UserID'] = userId.toString();
    if (recipes != null) request.fields['recipes'] = recipes;

    if (image != null) {
      request.files.add(http.MultipartFile.fromBytes('image', await image.readAsBytes(), filename: image.name));
    }

    final response = await request.send();
    if (response.statusCode != 201 && response.statusCode != 200) {
      final errorBody = await response.stream.bytesToString();
      throw Exception('Lỗi Server (${response.statusCode}): $errorBody');
    }
  }

  Future<void> updateTopping({
    required dynamic toppingId,
    required String name,
    required String price,
    String? description,
    required int status,
    String? recipes,
    XFile? image,
  }) async {
    var request = http.MultipartRequest(
      'POST',
      Uri.parse('$_baseUrl/api/toppings/update/$toppingId'),
    );
    request.headers.addAll(ApiConfig.headers);
    request.fields['ToppingName'] = name;
    request.fields['Price'] = price;
    request.fields['Description'] = description ?? '';
    request.fields['Status'] = status.toString();
    if (recipes != null) request.fields['recipes'] = recipes;

    if (image != null) {
      request.files.add(http.MultipartFile.fromBytes('image', await image.readAsBytes(), filename: image.name));
    }

    final response = await request.send();
    if (response.statusCode != 201 && response.statusCode != 200) {
      final errorBody = await response.stream.bytesToString();
      throw Exception('Lỗi Server (${response.statusCode}): $errorBody');
    }
  }

  Future<void> deleteTopping(dynamic id) async {
    final response = await http.delete(Uri.parse('$_baseUrl/api/toppings/$id'), headers: ApiConfig.headers);
    if (response.statusCode != 200) {
      throw Exception('Lỗi khi xóa: ${response.statusCode}');
    }
  }
}

