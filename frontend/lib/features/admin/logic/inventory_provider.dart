import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../data/inventory_repository.dart';
import '../../../core/models.dart';

/// Provider quản lý state cho trang Kho hàng.
/// Tuân thủ kiến trúc: Presentation → Logic (Provider) → Data (Repository).
class InventoryProvider extends ChangeNotifier {
  final InventoryRepository _repository = InventoryRepository();

  List<Product> products = [];
  List<Topping> toppings = [];
  bool isLoading = true;
  String? errorMessage;

  // ─── FETCH ───────────────────────────────────────────────

  Future<void> fetchAll() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        _repository.getProducts(),
        _repository.getToppings(),
      ]);
      products = results[0] as List<Product>;
      toppings = results[1] as List<Topping>;
    } catch (e) {
      errorMessage = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // ─── PRODUCTS ────────────────────────────────────────────

  Future<void> createProduct({
    required int categoryId,
    required String name,
    required String price,
    required String description,
    required int status,
    String? recipes,
    XFile? image,
  }) async {
    await _repository.createProduct(
      categoryId: categoryId,
      name: name,
      price: price,
      description: description,
      status: status,
      recipes: recipes,
      image: image,
    );
    await fetchAll();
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
    await _repository.updateProduct(
      productId: productId,
      categoryId: categoryId,
      name: name,
      price: price,
      description: description,
      status: status,
      recipes: recipes,
      image: image,
    );
    await fetchAll();
  }

  Future<void> deleteProduct(dynamic id) async {
    await _repository.deleteProduct(id);
    await fetchAll();
  }

  // ─── TOPPINGS ────────────────────────────────────────────

  Future<void> createTopping({
    required String name,
    required String price,
    String? description,
    required int status,
    String? recipes,
    XFile? image,
    int userId = 2,
  }) async {
    await _repository.createTopping(
      name: name,
      price: price,
      description: description,
      status: status,
      recipes: recipes,
      image: image,
      userId: userId,
    );
    await fetchAll();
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
    await _repository.updateTopping(
      toppingId: toppingId,
      name: name,
      price: price,
      description: description,
      status: status,
      recipes: recipes,
      image: image,
    );
    await fetchAll();
  }

  Future<void> deleteTopping(dynamic id) async {
    await _repository.deleteTopping(id);
    await fetchAll();
  }

  // ─── HELPERS ─────────────────────────────────────────────

  bool isProductAvailable(Product p) {
    return p.status == 1;
  }
}
