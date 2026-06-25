import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../core/api_config.dart';
import '../../../core/models.dart';

class PosRepository {
  Future<List<Category>> getCategories() async {
    final response = await http.get(Uri.parse('${ApiConfig.baseUrl}/api/categories'), headers: ApiConfig.headers);
    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return data.map((c) => Category.fromJson(c)).toList();
    }
    throw Exception('Failed to load categories');
  }

  Future<List<Product>> getProducts() async {
    final response = await http.get(Uri.parse('${ApiConfig.baseUrl}/api/products'), headers: ApiConfig.headers);
    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return data.map((p) => Product.fromJson(p)).toList();
    }
    throw Exception('Failed to load products');
  }

  Future<List<Topping>> getToppings() async {
    final response = await http.get(Uri.parse('${ApiConfig.baseUrl}/api/toppings'), headers: ApiConfig.headers);
    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return data.map((t) => Topping.fromJson(t)).toList();
    }
    throw Exception('Failed to load toppings');
  }
}
