import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../../../core/api_config.dart';

class WarehouseProvider extends ChangeNotifier {
  bool isLoading = false;
  String? errorMessage;
  
  List<dynamic> ingredients = [];

  Future<void> fetchIngredients() async {
    isLoading = true;
    notifyListeners();

    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}/api/inventory/ingredients'),
        headers: ApiConfig.headers,
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        ingredients = data['ingredients'] ?? [];
        errorMessage = null;
      } else {
        errorMessage = 'Lỗi tải danh sách nguyên liệu';
      }
    } catch (e) {
      errorMessage = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addIngredient(String name, String unit, double minStock, double basePrice) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/api/inventory/ingredients'),
        headers: ApiConfig.headers,
        body: json.encode({
          'name': name,
          'unit': unit,
          'minStockLevel': minStock,
          'basePrice': basePrice,
        }),
      );
      if (response.statusCode == 200) {
        await fetchIngredients();
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  Future<bool> updateIngredient(int id, String name, String unit, double minStock, double basePrice) async {
    try {
      final response = await http.put(
        Uri.parse('${ApiConfig.baseUrl}/api/inventory/ingredients/$id'),
        headers: ApiConfig.headers,
        body: json.encode({
          'name': name,
          'unit': unit,
          'minStockLevel': minStock,
          'basePrice': basePrice,
        }),
      );
      if (response.statusCode == 200) {
        await fetchIngredients();
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  Future<bool> deleteIngredient(int id) async {
    try {
      final response = await http.delete(
        Uri.parse('${ApiConfig.baseUrl}/api/inventory/ingredients/$id'),
        headers: ApiConfig.headers,
      );
      if (response.statusCode == 200) {
        await fetchIngredients();
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  Future<bool> importStock(int ingredientId, double amount, double totalCost) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/api/inventory/ingredients/$ingredientId/import'),
        headers: ApiConfig.headers,
        body: json.encode({'amount': amount, 'totalCost': totalCost}),
      );
      if (response.statusCode == 200) {
        await fetchIngredients();
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  Future<bool> checkStock(int ingredientId, double diffAmount) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/api/inventory/ingredients/$ingredientId/adjust'),
        headers: ApiConfig.headers,
        body: json.encode({'diffAmount': diffAmount}),
      );
      if (response.statusCode == 200) {
        await fetchIngredients();
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  Future<List<dynamic>> fetchRecipes(int productId) async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}/api/inventory/recipes/$productId'),
        headers: ApiConfig.headers,
      );
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['recipes'] ?? [];
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  Future<bool> addRecipe(int productId, int ingredientId, double amount) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/api/inventory/recipes/$productId'),
        headers: ApiConfig.headers,
        body: json.encode({
          'ingredientId': ingredientId,
          'amount': amount,
        }),
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  Future<bool> deleteRecipe(int recipeId) async {
    try {
      final response = await http.delete(
        Uri.parse('${ApiConfig.baseUrl}/api/inventory/recipes/$recipeId'),
        headers: ApiConfig.headers,
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}
