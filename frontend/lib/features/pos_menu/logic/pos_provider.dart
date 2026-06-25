import 'package:flutter/material.dart';
import '../../../core/models.dart';
import '../data/pos_repository.dart';

class PosProvider extends ChangeNotifier {
  final PosRepository _repository = PosRepository();

  List<Category> categories = [];
  List<Product> products = [];
  List<Topping> availableToppings = [];
  int selectedCategoryId = 0; // 0 means "All"
  bool isLoading = true;
  String? errorMessage;
  String searchQuery = '';

  Future<void> fetchInitialData() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        _repository.getCategories(),
        _repository.getProducts(),
        _repository.getToppings(),
      ]);

      categories = [
        Category(id: 0, name: 'Tất cả'),
        ...results[0] as List<Category>,
        Category(id: -1, name: 'Topping'),
      ];
      products = results[1] as List<Product>;
      availableToppings = results[2] as List<Topping>;
    } catch (e) {
      errorMessage = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void selectCategory(int id) {
    selectedCategoryId = id;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    searchQuery = query;
    notifyListeners();
  }

  List<dynamic> get filteredItems {
    List<dynamic> items;
    if (selectedCategoryId == 0) {
      items = [...products, ...availableToppings];
    } else if (selectedCategoryId == -1) {
      items = availableToppings;
    } else {
      items = products.where((p) => p.categoryId == selectedCategoryId).toList();
    }

    if (searchQuery.isNotEmpty) {
      final normalizedQuery = searchQuery.toLowerCase();
      items = items.where((item) {
        final name = item.name?.toLowerCase() ?? '';
        return name.contains(normalizedQuery);
      }).toList();
    }
    return items;
  }
}
