import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../logic/warehouse_provider.dart';
import '../../../core/app_theme.dart';
import '../../../core/api_config.dart';
import '../../../core/models.dart';
import '../logic/inventory_provider.dart';

class WarehouseScreen extends StatefulWidget {
  final bool isStaff;
  const WarehouseScreen({super.key, this.isStaff = false});

  @override
  State<WarehouseScreen> createState() => _WarehouseScreenState();
}

class _WarehouseScreenState extends State<WarehouseScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  dynamic _selectedRecipeItem;

  String _formatNumber(dynamic value) {
    if (value == null) return '0';
    double val = double.tryParse(value.toString()) ?? 0;
    if (val % 1 == 0) {
      String str = val.toInt().toString();
      return str.replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.');
    }
    return val.toString();
  }

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<WarehouseProvider>().fetchIngredients();
      context.read<InventoryProvider>().fetchAll();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _showIngredientDialog({Map<String, dynamic>? ingredient}) {
    final nameController = TextEditingController(text: ingredient?['Name']);
    final unitController = TextEditingController(text: ingredient?['Unit']);
    final priceController = TextEditingController(text: ingredient == null ? '0' : _formatNumber(ingredient['BasePrice']));
    final minStockController = TextEditingController(text: ingredient == null ? '' : _formatNumber(ingredient['MinStockLevel']));

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(ingredient == null ? 'Thêm Nguyên liệu' : 'Sửa Nguyên liệu', style: const TextStyle(color: AppTheme.darkBrown, fontWeight: FontWeight.bold)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nameController, autofocus: true, decoration: const InputDecoration(labelText: 'Tên nguyên liệu')),
              const SizedBox(height: 8),
              TextField(controller: unitController, decoration: const InputDecoration(labelText: 'Đơn vị tính (g, ml...)')),
              const SizedBox(height: 8),
              TextField(controller: priceController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Giá cơ bản (VNĐ)')),
              const SizedBox(height: 8),
              TextField(controller: minStockController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Mức cảnh báo hết hàng')),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Hủy', style: TextStyle(color: AppTheme.lightBrown))),
          ElevatedButton(
            onPressed: () async {
              final name = nameController.text;
              final unit = unitController.text;
              final minStock = double.tryParse(minStockController.text) ?? 0;
              final basePrice = double.tryParse(priceController.text) ?? 0;
              Navigator.pop(context);
              if (ingredient == null) {
                await context.read<WarehouseProvider>().addIngredient(name, unit, minStock, basePrice);
              } else {
                await context.read<WarehouseProvider>().updateIngredient(ingredient['IngredientID'], name, unit, minStock, basePrice);
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.greenHighlight, foregroundColor: Colors.white),
            child: const Text('Lưu'),
          ),
        ],
      ),
    );
  }

  void _showImportDialog(int ingredientId, String name, String unit, double basePrice) {
    final amountController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            double amount = double.tryParse(amountController.text) ?? 0;
            double total = amount * basePrice;

            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.inventory_2, color: AppTheme.greenHighlight),
                      const SizedBox(width: 8),
                      const Text('Nhập Kho', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.greenHighlight)),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text('$name • $unit', style: const TextStyle(fontSize: 14, color: AppTheme.lightBrown)),
                ],
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('SỐ LƯỢNG', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    TextField(
                      controller: amountController,
                      autofocus: true,
                      keyboardType: TextInputType.number,
                      onChanged: (v) => setState(() {}),
                      decoration: InputDecoration(
                        hintText: 'Nhập số lượng',
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(8)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('TỔNG TIỀN PHIẾU', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppTheme.lightBrown)),
                          const SizedBox(height: 4),
                          Text('${_formatNumber(total)} VNĐ', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.greenHighlight)),
                        ],
                      ),
                    )
                  ],
                ),
              ),
              actions: [
                OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  style: OutlinedButton.styleFrom(foregroundColor: Colors.red, side: const BorderSide(color: Colors.red)),
                  child: const Text('Hủy'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    final amount = double.tryParse(amountController.text) ?? 0;
                    final currentTotal = amount * basePrice;
                    Navigator.pop(context);
                    await context.read<WarehouseProvider>().importStock(ingredientId, amount, currentTotal);
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.grey[300], foregroundColor: Colors.black54),
                  child: const Text('Xác nhận ✓'),
                ),
              ],
            );
          }
        );
      },
    );
  }

  void _showInventoryCheckDialog(int ingredientId, String name, double currentStock) {
    final actualStockController = TextEditingController(text: currentStock % 1 == 0 ? currentStock.toInt().toString() : currentStock.toString());
    String reason = 'Hao hụt';

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            double actual = double.tryParse(actualStockController.text) ?? 0;
            double diff = actual - currentStock;

            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: const Text('Kiểm kê nguyên liệu', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.greenHighlight)),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Nguyên liệu:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(8)),
                      child: Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Tồn hiện tại:', style: TextStyle(fontSize: 12, color: AppTheme.lightBrown)),
                            Text(currentStock.toString(), style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.greenHighlight)),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Chênh lệch:', style: TextStyle(fontSize: 12, color: AppTheme.lightBrown)),
                            Text(diff.toString(), style: TextStyle(fontWeight: FontWeight.bold, color: diff < 0 ? Colors.red : (diff > 0 ? Colors.green : Colors.black))),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const Text('Tồn thực tế:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    TextField(
                      controller: actualStockController,
                      autofocus: true,
                      keyboardType: TextInputType.number,
                      onChanged: (v) => setState(() {}),
                      decoration: InputDecoration(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
              actions: [
                OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Hủy'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    Navigator.pop(context);
                    await context.read<WarehouseProvider>().checkStock(ingredientId, diff);
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00C853), foregroundColor: Colors.white),
                  child: const Text('Lưu kiểm kê'),
                ),
              ],
            );
          }
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Quản lý Kho Hàng',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppTheme.darkBrown),
                  ),
                  Text(
                    'Kiểm soát nguyên vật liệu và nhập tồn.',
                    style: TextStyle(fontSize: 14, color: AppTheme.lightBrown),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 24),
          TabBar(
            controller: _tabController,
            isScrollable: true,
            labelColor: Colors.white,
            unselectedLabelColor: AppTheme.lightBrown,
            indicator: BoxDecoration(
              color: AppTheme.darkBrown,
              borderRadius: BorderRadius.circular(8),
            ),
            indicatorSize: TabBarIndicatorSize.tab,
            dividerColor: Colors.transparent,
            tabs: [
              _buildTab(Icons.list_alt, 'Danh mục'),
              _buildTab(Icons.inventory, 'Tồn kho'),
              _buildTab(Icons.science, 'Công thức'),
            ],
          ),
          const SizedBox(height: 24),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildCategoryTab(),
                _buildStockTab(),
                _buildRecipeTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTab(IconData icon, String text) {
    return Tab(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 18),
            const SizedBox(width: 8),
            Text(text, style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryTab() {
    return Consumer<WarehouseProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading) return const Center(child: CircularProgressIndicator());
        return Container(
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                        Expanded(
                          child: TextField(
                            controller: _searchController,
                            onChanged: (val) {
                              setState(() {});
                            },
                            decoration: InputDecoration(
                              hintText: 'Tìm kiếm nguyên liệu...',
                              prefixIcon: const Icon(Icons.search),
                              filled: true,
                              fillColor: Colors.white,
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        if (!widget.isStaff)
                          ElevatedButton.icon(
                            onPressed: () => _showIngredientDialog(),
                            icon: const Icon(Icons.add),
                            label: const Text('Thêm nguyên liệu'),
                            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.greenHighlight, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14)),
                          )
                      ],
                    ),
                  ),
                  Container(color: Colors.white, child: _buildCategoryHeader()),
                  Expanded(
                    child: Builder(
                      builder: (context) {
                        final query = _searchController.text.toLowerCase();
                        final filteredList = provider.ingredients.where((item) {
                          final name = (item['Name'] ?? '').toString().toLowerCase();
                          return name.contains(query);
                        }).toList();

                        if (filteredList.isEmpty) {
                          return const Center(child: Text('Không tìm thấy nguyên liệu.'));
                        }

                        return ListView.separated(
                          itemCount: filteredList.length,
                          separatorBuilder: (c, i) => Divider(height: 1, color: Colors.grey.withOpacity(0.2)),
                          itemBuilder: (context, index) {
                            final item = filteredList[index];
                            return _buildCategoryRow(index + 1, item);
                          },
                        );
                      }
                    ),
                  ),
                ],
              ),
            );
      },
    );
  }

  Widget _buildCategoryHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      child: Row(
        children: [
          Expanded(flex: 1, child: Text('STT', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppTheme.lightBrown), textAlign: TextAlign.center)),
          Expanded(flex: 5, child: Text('Tên', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppTheme.lightBrown))),
          Expanded(flex: 1, child: Text('Đơn vị', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppTheme.lightBrown), textAlign: TextAlign.center)),
          Expanded(flex: 2, child: Text('Giá cơ bản', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppTheme.lightBrown), textAlign: TextAlign.right)),
          if (!widget.isStaff) Expanded(flex: 2, child: Text('Hành động', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppTheme.lightBrown), textAlign: TextAlign.right)),
        ],
      ),
    );
  }

  Widget _buildCategoryRow(int stt, Map<String, dynamic> item) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      child: Row(
        children: [
          Expanded(flex: 1, child: Text(stt.toString(), style: const TextStyle(color: AppTheme.darkBrown, fontSize: 13), textAlign: TextAlign.center)),
          Expanded(flex: 5, child: Text(item['Name'], style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.darkBrown, fontSize: 14))),
          Expanded(flex: 1, child: Text(item['Unit'], style: const TextStyle(color: AppTheme.darkBrown, fontSize: 13), textAlign: TextAlign.center)),
          Expanded(flex: 2, child: Text('${_formatNumber(item['BasePrice'])} đ', style: const TextStyle(color: AppTheme.darkBrown, fontSize: 13), textAlign: TextAlign.right)),
          if (!widget.isStaff)
            Expanded(
              flex: 2,
              child: Wrap(
                alignment: WrapAlignment.end,
                spacing: 8,
                children: [
                  IconButton(icon: const Icon(Icons.edit, size: 18, color: Colors.blue), padding: EdgeInsets.zero, constraints: const BoxConstraints(), onPressed: () => _showIngredientDialog(ingredient: item)),
                  IconButton(icon: const Icon(Icons.delete, size: 18, color: Colors.red), padding: EdgeInsets.zero, constraints: const BoxConstraints(), onPressed: () {
                     context.read<WarehouseProvider>().deleteIngredient(item['IngredientID']);
                  }),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildStockTab() {
    return Consumer<WarehouseProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading) return const Center(child: CircularProgressIndicator());
        return Container(
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.all(24.0),
                child: Text('Danh sách tồn kho', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.darkBrown)),
              ),
              Container(color: Colors.white, child: _buildStockHeader()),
              Expanded(
                child: ListView.separated(
                  itemCount: provider.ingredients.length,
                  separatorBuilder: (c, i) => Divider(height: 1, color: Colors.grey.withOpacity(0.2)),
                  itemBuilder: (context, index) {
                    final item = provider.ingredients[index];
                    return _buildStockRow(index + 1, item);
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStockHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      child: Row(
        children: [
          Expanded(flex: 1, child: Text('STT', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppTheme.lightBrown), textAlign: TextAlign.center)),
          Expanded(flex: 3, child: Text('Nguyên liệu', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppTheme.lightBrown))),
          Expanded(flex: 2, child: Text('Tồn kho', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppTheme.lightBrown), textAlign: TextAlign.center)),
          Expanded(flex: 1, child: Text('Đơn vị', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppTheme.lightBrown), textAlign: TextAlign.center)),
          Expanded(flex: 2, child: Text('Mức cảnh báo', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppTheme.lightBrown), textAlign: TextAlign.center)),
          Expanded(flex: 2, child: Text('Trạng thái', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppTheme.lightBrown), textAlign: TextAlign.center)),
          if (!widget.isStaff) Expanded(flex: 3, child: Text('Hành động', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppTheme.lightBrown), textAlign: TextAlign.center)),
        ],
      ),
    );
  }

  Widget _buildStockRow(int stt, Map<String, dynamic> item) {
    final currentStock = double.tryParse(item['CurrentStock'].toString()) ?? 0;
    final minStock = double.tryParse(item['MinStockLevel'].toString()) ?? 0;
    final isWarning = currentStock <= minStock;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      child: Row(
        children: [
          Expanded(flex: 1, child: Text(stt.toString(), style: const TextStyle(color: AppTheme.darkBrown, fontSize: 13), textAlign: TextAlign.center)),
          Expanded(flex: 3, child: Text(item['Name'], style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.darkBrown, fontSize: 14))),
          Expanded(flex: 2, child: Text(_formatNumber(currentStock), style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.darkBrown, fontSize: 13), textAlign: TextAlign.center)),
          Expanded(flex: 1, child: Text(item['Unit'], style: const TextStyle(color: AppTheme.darkBrown, fontSize: 13), textAlign: TextAlign.center)),
          Expanded(flex: 2, child: Text(_formatNumber(minStock), style: const TextStyle(color: AppTheme.darkBrown, fontSize: 13), textAlign: TextAlign.center)),
          Expanded(
            flex: 2,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircleAvatar(radius: 4, backgroundColor: isWarning ? Colors.orange : Colors.green),
                const SizedBox(width: 8),
                Text(isWarning ? 'Cảnh báo' : 'Bình thường', style: TextStyle(color: isWarning ? Colors.orange : Colors.green, fontSize: 12)),
              ],
            ),
          ),
          if (!widget.isStaff)
            Expanded(
              flex: 3,
              child: Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: [
                  _buildActionButton(Icons.add, 'Nhập', AppTheme.greenHighlight, () {
                    final basePrice = double.tryParse(item['BasePrice']?.toString() ?? '0') ?? 0;
                    _showImportDialog(item['IngredientID'], item['Name'], item['Unit'], basePrice);
                  }),
                  _buildActionButton(Icons.fact_check_outlined, 'Kiểm', Colors.blue[100]!, () => _showInventoryCheckDialog(item['IngredientID'], item['Name'], currentStock), textColor: Colors.blue[800]!),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildActionButton(IconData icon, String label, Color bgColor, VoidCallback onTap, {Color textColor = Colors.white}) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(6)),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: textColor),
            const SizedBox(width: 4),
            Text(label, style: TextStyle(color: textColor, fontSize: 12, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  Widget _buildRecipeTab() {
    return Consumer<InventoryProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading) return const Center(child: CircularProgressIndicator());
        
        final allItems = [...provider.products, ...provider.toppings];
        if (allItems.isEmpty) return const Center(child: Text('Chưa có dữ liệu sản phẩm/topping'));
        
        if (_selectedRecipeItem == null && allItems.isNotEmpty) {
          _selectedRecipeItem = allItems.first;
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 300,
              margin: const EdgeInsets.only(right: 24),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                    decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
                    child: const Text('Danh sách mặt hàng', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.darkBrown)),
                  ),
                  Expanded(
                    child: ListView.builder(
                      itemCount: allItems.length,
                      itemBuilder: (context, index) {
                        final item = allItems[index];
                        final isSelected = _selectedRecipeItem == item;
                        final isProduct = item is Product;
                        final name = isProduct ? (item).name : (item as Topping).name;
                        final image = isProduct ? (item).image : (item as Topping).image;
                        return InkWell(
                          onTap: () => setState(() => _selectedRecipeItem = item),
                          child: Container(
                            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: isSelected ? Colors.white : Colors.transparent,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: isSelected ? AppTheme.greenHighlight : Colors.transparent),
                              boxShadow: isSelected ? [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4)] : null,
                            ),
                            child: Row(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: image != null && image.isNotEmpty
                                      ? Image.network('${ApiConfig.baseUrl}${image.startsWith('/') ? '' : '/'}$image', width: 40, height: 40, fit: BoxFit.cover, errorBuilder: (c,e,s) => Container(width: 40, height: 40, color: Colors.grey[200], child: const Icon(Icons.broken_image, size: 20)))
                                      : Container(width: 40, height: 40, color: Colors.grey[200], child: const Icon(Icons.image, size: 20)),
                                ),
                                const SizedBox(width: 12),
                                Expanded(child: Text(name, style: TextStyle(fontWeight: isSelected ? FontWeight.bold : FontWeight.normal, color: isSelected ? AppTheme.greenHighlight : AppTheme.darkBrown))),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Container(
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
                child: _selectedRecipeItem == null ? const SizedBox() : _buildRecipeDetail(_selectedRecipeItem),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildRecipeDetail(dynamic item) {
    final isProduct = item is Product;
    final name = isProduct ? (item).name : (item as Topping).name;
    final price = isProduct ? (item).basePrice : (item as Topping).price;
    final image = isProduct ? (item).image : (item as Topping).image;
    final recipes = isProduct ? (item).recipes : (item as Topping).recipes;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.all(32.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: image != null && image.isNotEmpty
                    ? Image.network('${ApiConfig.baseUrl}${image.startsWith('/') ? '' : '/'}$image', width: 120, height: 120, fit: BoxFit.cover, errorBuilder: (c,e,s) => Container(width: 120, height: 120, color: Colors.grey[200], child: const Icon(Icons.broken_image, size: 40)))
                    : Container(width: 120, height: 120, color: Colors.grey[200], child: const Icon(Icons.image, size: 40)),
              ),
              const SizedBox(width: 24),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: AppTheme.darkBrown)),
                    const SizedBox(height: 8),
                    Text('Giá: ${price % 1 == 0 ? price.toInt() : price}đ', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.greenHighlight)),
                  ],
                ),
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: const [
                  Icon(Icons.receipt_long, color: AppTheme.greenHighlight, size: 20),
                  SizedBox(width: 8),
                  Text('Nguyên liệu', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.darkBrown)),
                ],
              ),
              const SizedBox(height: 16),
              if (recipes == null || recipes.isEmpty)
                const Text('Chưa có công thức nguyên liệu cho mặt hàng này.', style: TextStyle(color: AppTheme.lightBrown, fontStyle: FontStyle.italic))
              else
                Wrap(
                  spacing: 16,
                  runSpacing: 16,
                  children: recipes.map<Widget>((r) {
                    return Container(
                      width: 250,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(color: AppTheme.creamBackground, borderRadius: BorderRadius.circular(12)),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(child: Text(r['name'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.darkBrown))),
                          Text('${r['amount']} ${r['unit']}', style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.greenHighlight)),
                        ],
                      ),
                    );
                  }).toList(),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
