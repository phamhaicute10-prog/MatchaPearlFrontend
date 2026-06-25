import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/app_theme.dart';
import '../../../core/api_config.dart';
import '../../../core/models.dart';
import '../../../core/utils/responsive.dart';
import '../../cart/presentation/checkout_screen.dart';
import '../logic/pos_provider.dart';
import '../../cart/logic/cart_provider.dart';

class PosScreen extends StatefulWidget {
  const PosScreen({super.key});

  @override
  State<PosScreen> createState() => _PosScreenState();
}

class _PosScreenState extends State<PosScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PosProvider>().fetchInitialData();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showCustomizationPopup(Product product, {OrderItem? editItem, int? editIndex}) {
    String selectedSugar = editItem?.sugarLevel ?? '100%';
    String selectedIce = editItem?.iceLevel ?? '100%';
    List<Topping> selectedToppings = editItem != null ? List.from(editItem.toppings) : [];
    final availableToppings = context.read<PosProvider>().availableToppings;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            double currentTotal = product.basePrice + selectedToppings.fold(0, (sum, t) => sum + t.price);

            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: Text(product.name, style: const TextStyle(fontWeight: FontWeight.bold)),
              content: SizedBox(
                width: Responsive.isMobile(context) ? MediaQuery.of(context).size.width * 0.9 : 400,
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('Mức đường', style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Row(
                        children: ['0%', '50%', '100%'].map((level) => Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: ChoiceChip(
                              label: Text(level),
                              selected: selectedSugar == level,
                              selectedColor: AppTheme.greenHighlight.withOpacity(0.2),
                              onSelected: (bool selected) {
                                if (selected) setStateDialog(() => selectedSugar = level);
                              },
                            ),
                          ),
                        )).toList(),
                      ),
                      const SizedBox(height: 16),
                      const Text('Mức đá', style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Row(
                        children: ['0%', '50%', '100%'].map((level) => Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: ChoiceChip(
                              label: Text(level),
                              selected: selectedIce == level,
                              selectedColor: AppTheme.greenHighlight.withOpacity(0.2),
                              onSelected: (bool selected) {
                                if (selected) setStateDialog(() => selectedIce = level);
                              },
                            ),
                          ),
                        )).toList(),
                      ),
                      const SizedBox(height: 16),
                      const Text('Topping', style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      ...availableToppings.map((t) {
                        final isOutOfStock = t.status == 0;
                        return Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey.shade300),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(12),
                            onTap: isOutOfStock ? null : () {
                              setStateDialog(() {
                                if (!selectedToppings.contains(t)) {
                                  selectedToppings.add(t);
                                } else {
                                  selectedToppings.remove(t);
                                }
                              });
                            },
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                              child: Row(
                                children: [
                                  Checkbox(
                                    value: isOutOfStock ? false : selectedToppings.contains(t),
                                    activeColor: AppTheme.greenHighlight,
                                    onChanged: isOutOfStock ? null : (bool? value) {
                                      setStateDialog(() {
                                        if (value == true) {
                                          selectedToppings.add(t);
                                        } else {
                                          selectedToppings.remove(t);
                                        }
                                      });
                                    },
                                  ),
                                  Expanded(
                                    child: Text(
                                      isOutOfStock ? '${t.name} (Hết hàng)' : t.name,
                                      style: TextStyle(color: isOutOfStock ? Colors.grey : AppTheme.darkBrown, fontSize: 14),
                                    ),
                                  ),
                                  Text(
                                    '+${t.price.toStringAsFixed(0)}đ',
                                    style: TextStyle(color: isOutOfStock ? Colors.grey : AppTheme.greenHighlight, fontWeight: FontWeight.bold),
                                  ),
                                  const SizedBox(width: 8),
                                ],
                              ),
                            ),
                          ),
                        );
                      }),
                      const SizedBox(height: 24),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(color: AppTheme.sidebarBackground, borderRadius: BorderRadius.circular(12)),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Tổng cộng:', style: TextStyle(fontWeight: FontWeight.bold)),
                            Text('${currentTotal.toStringAsFixed(0)}đ', style: const TextStyle(fontWeight: FontWeight.w900, color: AppTheme.greenHighlight, fontSize: 18)),
                          ],
                        ),
                      )
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Hủy', style: TextStyle(color: AppTheme.lightBrown)),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: AppTheme.greenHighlight, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                  onPressed: () {
                    final newItem = OrderItem(
                      product: product,
                      sugarLevel: selectedSugar,
                      iceLevel: selectedIce,
                      quantity: editItem?.quantity ?? 1,
                      toppings: List.from(selectedToppings),
                    );
                    context.read<CartProvider>().addToCart(newItem, editIndex: editIndex);
                    Navigator.pop(context);
                  },
                  child: Text(editIndex != null ? 'Cập nhật' : 'Thêm vào giỏ', style: const TextStyle(color: Colors.white)),
                ),
              ],
            );
          }
        );
      },
    );
  }

  void _addToppingAsStandalone(Topping topping) {
    final virtualProduct = Product(
      id: -1000 - topping.id, 
      categoryId: -1,
      name: topping.name,
      basePrice: topping.price,
      description: topping.description,
      image: topping.image,
      status: 1,
    );

    final newItem = OrderItem(
      product: virtualProduct,
      sugarLevel: '-',
      iceLevel: '-',
      quantity: 1,
      toppings: [],
    );

    context.read<CartProvider>().addToCart(newItem);
  }

  void _showMobileCartSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.85,
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24))
          ),
          child: Column(
            children: [
              Container(
                margin: const EdgeInsets.symmetric(vertical: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2)),
              ),
              Expanded(child: _buildCartSection(isMobile: true)),
            ],
          ),
        );
      }
    );
  }

  Widget _buildMenuSection(PosProvider posProvider, {required bool isMobile}) {
    return Container(
      padding: EdgeInsets.all(isMobile ? 16 : 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Search Bar
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0, 2)),
              ],
            ),
            child: TextField(
              controller: _searchController,
              style: const TextStyle(color: AppTheme.darkBrown, fontSize: 15),
              decoration: InputDecoration(
                hintText: 'Tìm kiếm sản phẩm...',
                hintStyle: const TextStyle(color: AppTheme.lightBrown, fontSize: 15),
                prefixIcon: const Icon(Icons.search, color: AppTheme.lightBrown, size: 22),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, color: AppTheme.lightBrown, size: 20),
                        onPressed: () {
                          _searchController.clear();
                          context.read<PosProvider>().setSearchQuery('');
                          setState(() {});
                        },
                      )
                    : null,
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              ),
              onChanged: (val) {
                context.read<PosProvider>().setSearchQuery(val);
                setState(() {});
              },
            ),
          ),
          const SizedBox(height: 16),
          // Category tabs
          SizedBox(
            height: 40,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: posProvider.categories.length,
              itemBuilder: (context, index) {
                final cat = posProvider.categories[index];
                final isSelected = cat.id == posProvider.selectedCategoryId;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(cat.name, style: TextStyle(color: isSelected ? Colors.white : AppTheme.darkBrown, fontWeight: FontWeight.bold, fontSize: isMobile ? 12 : 14)),
                    selected: isSelected,
                    selectedColor: AppTheme.greenHighlight,
                    backgroundColor: Colors.white,
                    onSelected: (val) {
                      context.read<PosProvider>().selectCategory(cat.id);
                    },
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          // Product Grid
          Expanded(
            child: posProvider.isLoading 
              ? const Center(child: CircularProgressIndicator())
              : posProvider.errorMessage != null
                ? Center(child: Text('Lỗi kết nối Server: ${posProvider.errorMessage}', style: const TextStyle(color: Colors.red)))
                : posProvider.filteredItems.isEmpty
                  ? const Center(child: Text('Không có sản phẩm nào.'))
                  : GridView.builder(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: isMobile ? 2 : 3,
                      childAspectRatio: isMobile ? 0.75 : 0.8,
                      crossAxisSpacing: isMobile ? 12 : 16,
                      mainAxisSpacing: isMobile ? 12 : 16,
                    ),
                    itemCount: posProvider.filteredItems.length,
                    itemBuilder: (context, index) {
                      final item = posProvider.filteredItems[index];
                      final isProduct = item is Product;
                      final String name = item.name ?? '';
                      final String? image = item.image;
                      final double price = isProduct ? item.basePrice : item.price;
                      final bool isOutOfStock = isProduct && item.status == 0;

                      return Opacity(
                        opacity: isOutOfStock ? 0.5 : 1.0,
                        child: InkWell(
                          onTap: () {
                            if (isProduct) {
                              if (!isOutOfStock) _showCustomizationPopup(item);
                            } else {
                              _addToppingAsStandalone(item as Topping);
                            }
                          },
                          child: Container(
                            clipBehavior: Clip.antiAlias,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))],
                            ),
                            child: Stack(
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: Container(
                                        width: double.infinity,
                                        color: AppTheme.sidebarBackground,
                                        child: (image != null && image.isNotEmpty)
                                          ? Image.network(
                                              '${ApiConfig.baseUrl}$image',
                                              fit: BoxFit.cover,
                                              errorBuilder: (context, error, stackTrace) => const Icon(Icons.broken_image, size: 40, color: AppTheme.lightBrown),
                                            )
                                          : Icon(isProduct ? Icons.local_cafe : Icons.blur_on, size: 40, color: AppTheme.lightBrown),
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.all(12),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(name, style: TextStyle(fontWeight: FontWeight.bold, fontSize: isMobile ? 12 : 14), maxLines: 2, overflow: TextOverflow.ellipsis),
                                          const SizedBox(height: 4),
                                          Text('${price.toStringAsFixed(0)}đ', style: TextStyle(fontWeight: FontWeight.w900, color: AppTheme.greenHighlight, fontSize: isMobile ? 14 : 16)),
                                        ],
                                      ),
                                    )
                                  ],
                                ),
                                if (isOutOfStock)
                                  Container(
                                    color: Colors.black12,
                                    child: Center(
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                        decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(20)),
                                        child: const Text('HẾT HÀNG', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 10)),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildCartSection({required bool isMobile}) {
    final cartProvider = context.watch<CartProvider>();
    return Container(
      color: Colors.white,
      padding: EdgeInsets.all(isMobile ? 16 : 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Giỏ hàng (${cartProvider.cart.length} món)', style: TextStyle(fontSize: isMobile ? 20 : 24, fontWeight: FontWeight.bold, color: AppTheme.darkBrown)),
          const SizedBox(height: 16),
          Expanded(
            child: cartProvider.cart.isEmpty 
              ? const Center(child: Text('Chưa có món nào', style: TextStyle(color: AppTheme.lightBrown)))
              : ListView.builder(
              itemCount: cartProvider.cart.length,
              itemBuilder: (context, index) {
                final item = cartProvider.cart[index];
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(border: Border.all(color: AppTheme.sidebarBackground), borderRadius: BorderRadius.circular(12)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(child: Text(item.product.name, style: const TextStyle(fontWeight: FontWeight.bold))),
                          Text('${item.subTotal.toStringAsFixed(0)}đ', style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.greenHighlight)),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text('Đường: ${item.sugarLevel} - Đá: ${item.iceLevel}', style: const TextStyle(fontSize: 12, color: AppTheme.lightBrown)),
                      if (item.toppings.isNotEmpty)
                        Text('+ ${item.toppings.map((e) => e.name).join(", ")}', style: const TextStyle(fontSize: 12, color: AppTheme.lightBrown, fontStyle: FontStyle.italic)),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              InkWell(onTap: () => context.read<CartProvider>().removeFromCart(index), child: const Icon(Icons.delete_outline, size: 22, color: Colors.red)),
                              const SizedBox(width: 16),
                              InkWell(onTap: () => _showCustomizationPopup(item.product, editItem: item, editIndex: index), child: const Icon(Icons.edit_outlined, size: 22, color: AppTheme.lightBrown)),
                            ],
                          ),
                          Row(
                            children: [
                              IconButton(padding: EdgeInsets.zero, constraints: const BoxConstraints(), icon: const Icon(Icons.remove_circle_outline, size: 24), onPressed: () => context.read<CartProvider>().decreaseQuantity(index)),
                              const SizedBox(width: 8),
                              Text('${item.quantity}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                              const SizedBox(width: 8),
                              IconButton(padding: EdgeInsets.zero, constraints: const BoxConstraints(), icon: const Icon(Icons.add_circle_outline, size: 24), onPressed: () => context.read<CartProvider>().increaseQuantity(index)),
                            ],
                          )
                        ],
                      )
                    ],
                  ),
                );
              },
            ),
          ),
          const Divider(),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Tổng thanh toán:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              Text('${cartProvider.totalCart.toStringAsFixed(0)}đ', style: const TextStyle(fontWeight: FontWeight.w900, color: AppTheme.greenHighlight, fontSize: 24)),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.greenHighlight, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
              onPressed: cartProvider.cart.isEmpty ? null : () async {
                if (isMobile) Navigator.pop(context); // Close bottom sheet
                bool? isSuccess = await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => CheckoutScreen(cart: cartProvider.cart, totalAmount: cartProvider.totalCart)),
                );
                if (isSuccess == true) context.read<CartProvider>().clearCart();
              },
              child: const Text('Thanh toán', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
            ),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final posProvider = context.watch<PosProvider>();
    final cartProvider = context.watch<CartProvider>();

    return Responsive(
      mobile: Scaffold(
        backgroundColor: Colors.transparent,
        body: _buildMenuSection(posProvider, isMobile: true),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: _showMobileCartSheet,
          backgroundColor: AppTheme.greenHighlight,
          icon: const Icon(Icons.shopping_cart, color: Colors.white),
          label: Text(
            '${cartProvider.cart.length} món - ${cartProvider.totalCart.toStringAsFixed(0)}đ',
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
        ),
      ),
      tablet: Row(
        children: [
          Expanded(flex: 2, child: _buildMenuSection(posProvider, isMobile: false)),
          Expanded(flex: 1, child: _buildCartSection(isMobile: false)),
        ],
      ),
    );
  }
}
