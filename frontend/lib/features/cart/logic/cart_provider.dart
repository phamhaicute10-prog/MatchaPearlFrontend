import 'package:flutter/material.dart';
import '../../../core/models.dart';

class CartProvider extends ChangeNotifier {
  List<OrderItem> cart = [];

  double get totalCart => cart.fold(0, (sum, item) => sum + item.subTotal);

  bool _areToppingsIdentical(List<Topping> a, List<Topping> b) {
    if (a.length != b.length) return false;
    final aIds = a.map((t) => t.id).toList()..sort();
    final bIds = b.map((t) => t.id).toList()..sort();
    for (int i = 0; i < aIds.length; i++) {
      if (aIds[i] != bIds[i]) return false;
    }
    return true;
  }

  void addToCart(OrderItem newItem, {int? editIndex}) {
    if (editIndex != null) {
      // Nếu đang edit, kiểm tra xem có gộp được với món khác không (trừ chính nó)
      bool merged = false;
      for (int i = 0; i < cart.length; i++) {
        if (i != editIndex && 
            cart[i].product.id == newItem.product.id && 
            cart[i].sugarLevel == newItem.sugarLevel && 
            cart[i].iceLevel == newItem.iceLevel &&
            _areToppingsIdentical(cart[i].toppings, newItem.toppings)) {
          
          cart[i].quantity += newItem.quantity;
          cart.removeAt(editIndex);
          merged = true;
          break;
        }
      }
      
      if (!merged) {
        // Nếu không gộp được, thay thế ngay tại vị trí cũ
        cart[editIndex] = newItem;
      }
    } else {
      // Logic thêm mới bình thường
      bool added = false;
      for (var item in cart) {
        if (item.product.id == newItem.product.id && 
            item.sugarLevel == newItem.sugarLevel && 
            item.iceLevel == newItem.iceLevel &&
            _areToppingsIdentical(item.toppings, newItem.toppings)) {
          item.quantity += newItem.quantity;
          added = true;
          break;
        }
      }
      
      if (!added) {
        cart.add(newItem);
      }
    }
    notifyListeners();
  }

  void removeFromCart(int index) {
    cart.removeAt(index);
    notifyListeners();
  }

  void decreaseQuantity(int index) {
    if (cart[index].quantity > 1) {
      cart[index].quantity--;
    } else {
      cart.removeAt(index);
    }
    notifyListeners();
  }

  void increaseQuantity(int index) {
    cart[index].quantity++;
    notifyListeners();
  }

  void clearCart() {
    cart.clear();
    notifyListeners();
  }
}
