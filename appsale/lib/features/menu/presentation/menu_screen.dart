import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../core/app_theme.dart';
import '../../../core/api_config.dart';
import '../../../core/utils/responsive.dart';
import '../logic/menu_provider.dart';
import '../../cart/logic/cart_provider.dart';
import '../../cart/presentation/cart_screen.dart';

class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key});

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  String _selectedCategory = 'Tất cả';
  final TextEditingController _searchController = TextEditingController();
  final NumberFormat _currencyFormat = NumberFormat.currency(locale: 'vi_VN', symbol: 'đ');

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<MenuProvider>().fetchMenuData();
    });
  }

  Widget _buildCategoryList(List<dynamic> categories) {
    return SizedBox(
      height: 40,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          _buildCategoryChip('Tất cả'),
          ...categories.map((c) => _buildCategoryChip(c['CategoryName'] ?? '')),
          _buildCategoryChip('Topping'),
        ],
      ),
    );
  }

  Widget _buildCategoryChip(String label) {
    if (label.isEmpty) return const SizedBox.shrink();
    final isSelected = _selectedCategory == label;
    return Padding(
      padding: const EdgeInsets.only(right: 8.0),
      child: ChoiceChip(
        label: Text(label, style: TextStyle(fontWeight: FontWeight.bold, color: isSelected ? Colors.white : AppTheme.darkText)),
        selected: isSelected,
        selectedColor: AppTheme.primaryGreen,
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: BorderSide(color: isSelected ? AppTheme.primaryGreen : Colors.grey.shade300)),
        onSelected: (bool selected) {
          setState(() {
            _selectedCategory = label;
          });
        },
      ),
    );
  }

  void _showCustomizationBottomSheet(BuildContext context, dynamic product, String name, double basePrice, String imageUrl, int productId) {
    String selectedSugar = '100%';
    String selectedIce = '100%';
    List<dynamic> selectedToppings = [];
    final availableToppings = context.read<MenuProvider>().toppings;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setStateSheet) {
            double currentTotal = basePrice + selectedToppings.fold(0, (sum, t) => sum + (t['price'] as double));

            return Container(
              height: MediaQuery.of(context).size.height * 0.85,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40, height: 4,
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2)),
                    ),
                  ),
                  Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: AppTheme.darkText)),
                  const SizedBox(height: 16),
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Mức đường', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                          const SizedBox(height: 8),
                          Row(
                            children: ['0%', '50%', '100%'].map((level) => Expanded(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 4),
                                child: ChoiceChip(
                                  label: Text(level),
                                  selected: selectedSugar == level,
                                  selectedColor: AppTheme.primaryGreen.withOpacity(0.2),
                                  onSelected: (bool selected) {
                                    if (selected) setStateSheet(() => selectedSugar = level);
                                  },
                                ),
                              ),
                            )).toList(),
                          ),
                          const SizedBox(height: 24),
                          const Text('Mức đá', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                          const SizedBox(height: 8),
                          Row(
                            children: ['0%', '50%', '100%'].map((level) => Expanded(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 4),
                                child: ChoiceChip(
                                  label: Text(level),
                                  selected: selectedIce == level,
                                  selectedColor: AppTheme.primaryGreen.withOpacity(0.2),
                                  onSelected: (bool selected) {
                                    if (selected) setStateSheet(() => selectedIce = level);
                                  },
                                ),
                              ),
                            )).toList(),
                          ),
                          const SizedBox(height: 24),
                          const Text('Topping', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                          const SizedBox(height: 8),
                          ...availableToppings.map((t) {
                            final double toppingPrice = t['Price'] is String ? double.tryParse(t['Price']) ?? 0.0 : (t['Price'] as num).toDouble();
                            final isSelected = selectedToppings.any((st) => st['id'] == t['ToppingID']);
                            return Container(
                              margin: const EdgeInsets.only(bottom: 8),
                              decoration: BoxDecoration(
                                border: Border.all(color: Colors.grey.shade300),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(12),
                                onTap: () {
                                  setStateSheet(() {
                                    if (!isSelected) {
                                      selectedToppings.add({'id': t['ToppingID'], 'name': t['ToppingName'], 'price': toppingPrice});
                                    } else {
                                      selectedToppings.removeWhere((st) => st['id'] == t['ToppingID']);
                                    }
                                  });
                                },
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                                  child: Row(
                                    children: [
                                      Checkbox(
                                        value: isSelected,
                                        activeColor: AppTheme.primaryGreen,
                                        onChanged: (bool? value) {
                                          setStateSheet(() {
                                            if (value == true) {
                                              selectedToppings.add({'id': t['ToppingID'], 'name': t['ToppingName'], 'price': toppingPrice});
                                            } else {
                                              selectedToppings.removeWhere((st) => st['id'] == t['ToppingID']);
                                            }
                                          });
                                        },
                                      ),
                                      Expanded(
                                        child: Text(t['ToppingName'] ?? '', style: const TextStyle(color: AppTheme.darkText, fontSize: 14)),
                                      ),
                                      Text('+${_currencyFormat.format(toppingPrice)}', style: const TextStyle(color: AppTheme.primaryGreen, fontWeight: FontWeight.bold)),
                                      const SizedBox(width: 8),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          }),
                          const SizedBox(height: 40), // Spacer cho nút dưới cùng
                        ],
                      ),
                    ),
                  ),
                  SafeArea(
                    bottom: true, top: false,
                    child: Container(
                      padding: const EdgeInsets.only(top: 16, bottom: 16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Tổng cộng', style: TextStyle(color: AppTheme.darkText)),
                              Text(_currencyFormat.format(currentTotal), style: const TextStyle(fontWeight: FontWeight.w900, color: AppTheme.errorRed, fontSize: 20)),
                            ],
                          ),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.errorRed,
                              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            onPressed: () {
                              context.read<CartProvider>().addToCart(CartItem(
                                productId: productId,
                                name: name,
                                price: basePrice,
                                image: imageUrl,
                                sugarLevel: selectedSugar,
                                iceLevel: selectedIce,
                                toppings: selectedToppings,
                              ));
                              Navigator.pop(context);
                              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Đã thêm vào giỏ hàng'), duration: Duration(seconds: 1)));
                            },
                            child: const Text('Thêm vào giỏ', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          }
        );
      },
    );
  }

  Widget _buildProductGrid(List<dynamic> products) {
    final bool isToppingTab = _selectedCategory == 'Topping';
    final List<dynamic> itemsToRender = isToppingTab ? context.read<MenuProvider>().toppings : products;

    // Lọc theo Category và Tìm kiếm
    final filtered = itemsToRender.where((p) {
      if (isToppingTab) {
        final name = (p['ToppingName'] ?? '').toString().toLowerCase();
        return name.contains(_searchController.text.toLowerCase());
      } else {
        final categories = context.read<MenuProvider>().categories;
        final pCatId = p['CategoryID'].toString();
        final cat = categories.firstWhere((c) => c['CategoryID'].toString() == pCatId, orElse: () => null);
        final categoryName = (cat != null ? cat['CategoryName'] : p['CategoryName'])?.toString().trim();

        final matchCategory = _selectedCategory == 'Tất cả' || categoryName == _selectedCategory.trim();
        final productName = (p['ProductName'] ?? '').toString().toLowerCase();
        final matchSearch = productName.contains(_searchController.text.toLowerCase());
        return matchCategory && matchSearch;
      }
    }).toList();

    if (filtered.isEmpty) {
      return const Center(child: Text('Không tìm thấy món nào.', style: TextStyle(color: Colors.grey)));
    }

    final isLandscape = MediaQuery.of(context).orientation == Orientation.landscape;
    final int crossAxisCount = isLandscape ? (Responsive.isDesktop(context) ? 5 : 4) : 2;

    return GridView.builder(
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        childAspectRatio: 0.6, // Tăng chiều cao để chữ không bị chen chúc
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemCount: filtered.length,
      itemBuilder: (context, index) {
        final item = filtered[index];
        final bool isTopping = _selectedCategory == 'Topping';
        
        final int productId = (isTopping ? (item['ToppingID'] is int ? item['ToppingID'] : int.tryParse(item['ToppingID'].toString()) ?? 0) : (item['ProductID'] is int ? item['ProductID'] : int.tryParse(item['ProductID'].toString()) ?? 0)).toInt();
        final name = (isTopping ? item['ToppingName'] : item['ProductName']) ?? '';
        final price = isTopping 
          ? (item['Price'] is String ? double.tryParse(item['Price']) ?? 0.0 : (item['Price'] as num).toDouble())
          : (item['BasePrice'] is String ? double.tryParse(item['BasePrice']) ?? 0.0 : (item['BasePrice'] as num).toDouble());
        final imageUrl = item['Image'] ?? '';
        final isBestseller = !isTopping && (productId % 3 == 0);

        return Card(
          clipBehavior: Clip.antiAlias,
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Phần ảnh
              Expanded(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Container(
                      color: Colors.white,
                      child: imageUrl.isNotEmpty
                          ? Image.network('${ApiConfig.baseUrl}${imageUrl.startsWith('/') ? '' : '/'}$imageUrl', fit: BoxFit.cover, errorBuilder: (_,_,_) => const Icon(Icons.local_cafe, size: 50, color: AppTheme.lightGreen))
                          : const Icon(Icons.local_cafe, size: 50, color: AppTheme.lightGreen),
                    ),
                    if (isBestseller)
                      Positioned(
                        top: 8, left: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(color: AppTheme.errorRed, borderRadius: BorderRadius.circular(8)),
                          child: const Text('BESTSELLER', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                        ),
                      ),
                  ],
                ),
              ),
              // Phần thông tin
              Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppTheme.darkText), maxLines: 2, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 4),
                    Text(_currencyFormat.format(price), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppTheme.errorRed)), // Giá màu đỏ giống mẫu
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          foregroundColor: AppTheme.errorRed,
                          side: const BorderSide(color: AppTheme.errorRed),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)
                        ),
                        onPressed: () {
                          if (isTopping) {
                            // Thêm trực tiếp Topping vào giỏ hàng (coi Topping là một món riêng lẻ)
                            context.read<CartProvider>().addToCart(CartItem(
                              productId: -1000 - productId, // Dùng ID âm để phân biệt với Product
                              name: name,
                              price: price,
                              image: imageUrl,
                              sugarLevel: '-',
                              iceLevel: '-',
                              toppings: [], // Topping đứng độc lập thì không có topping con
                            ));
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Đã thêm topping vào giỏ hàng'), duration: Duration(seconds: 1)));
                          } else {
                            _showCustomizationBottomSheet(context, item, name, price, imageUrl, productId);
                          }
                        },
                        child: const Text('Thêm vào giỏ'),
                      ),
                    )
                  ],
                ),
              )
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.creamBackground,
      appBar: AppBar(
        title: const Text('Thực đơn'),
        centerTitle: true,
        actions: [
          Consumer<CartProvider>(
            builder: (context, cart, child) {
              return Stack(
                alignment: Alignment.center,
                children: [
                  IconButton(
                    icon: const Icon(Icons.shopping_bag, color: AppTheme.primaryGreen, size: 32),
                    onPressed: () {
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const CartScreen()));
                    },
                  ),
                  if (cart.totalItems > 0)
                    Positioned(
                      right: 8,
                      top: 8,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(color: AppTheme.errorRed, shape: BoxShape.circle),
                        constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                        child: Text('${cart.totalItems}', style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
                      ),
                    )
                ],
              );
            }
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Consumer<MenuProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator(color: AppTheme.primaryGreen));
          }
          if (provider.errorMessage != null) {
            return Center(child: Text(provider.errorMessage!));
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                // Thanh tìm kiếm
                TextField(
                  controller: _searchController,
                  onChanged: (value) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'Tìm trái cây, trà xanh, matcha...',
                    prefixIcon: const Icon(Icons.search, color: AppTheme.lightGreen),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none),
                    contentPadding: const EdgeInsets.symmetric(vertical: 0),
                  ),
                ),
                const SizedBox(height: 24),
                // Danh mục
                _buildCategoryList(provider.categories),
                const SizedBox(height: 24),
                // Lưới sản phẩm
                _buildProductGrid(provider.products),
              ],
            ),
          );
        },
      ),
    );
  }
}
