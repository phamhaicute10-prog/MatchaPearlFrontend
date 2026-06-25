import 'package:flutter/material.dart';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../core/app_theme.dart';
import '../../../core/api_config.dart';
import '../../../core/models.dart';
import '../logic/inventory_provider.dart';
import '../logic/warehouse_provider.dart';
import '../../../shared/widgets/pagination_widget.dart';

class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key});
  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  int _selectedTab = 0;
  String _searchQuery = '';
  int _currentPage = 1;
  final int _pageSize = 5;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<InventoryProvider>().fetchAll();
      context.read<WarehouseProvider>().fetchIngredients();
    });
  }

  String get baseUrl => ApiConfig.baseUrl;

  String _formatCurrency(dynamic value) {
    if (value == null) return '0đ';
    double amount = double.tryParse(value.toString()) ?? 0;
    final formatter = NumberFormat('#,###', 'vi_VN');
    return '${formatter.format(amount)}đ';
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<InventoryProvider>();
    List<dynamic> fullList = _selectedTab == 0 ? provider.products : provider.toppings;
    List<dynamic> filteredList = fullList.where((item) {
      String name = item.name ?? '';
      return name.toLowerCase().contains(_searchQuery.toLowerCase());
    }).toList();

    int totalPages = (filteredList.length / _pageSize).ceil();
    if (totalPages < 1) totalPages = 1;
    if (_currentPage > totalPages) _currentPage = totalPages;

    int startIndex = (_currentPage - 1) * _pageSize;
    int endIndex = startIndex + _pageSize;
    if (endIndex > filteredList.length) endIndex = filteredList.length;
    List<dynamic> paginatedList = filteredList.isEmpty ? [] : filteredList.sublist(startIndex, endIndex);

    return Padding(
      padding: const EdgeInsets.all(40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Quản lý Mặt hàng', style: TextStyle(fontSize: 32, fontWeight: FontWeight.w900, color: AppTheme.darkBrown)),
                          const SizedBox(height: 8),
                          Text(_selectedTab == 0 ? 'Quản lý sản phẩm.' : 'Quản lý Topping.', style: const TextStyle(fontSize: 14, color: AppTheme.lightBrown)),
                        ],
                      ),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(color: AppTheme.sidebarBackground, borderRadius: BorderRadius.circular(12)),
                            child: Row(children: [_buildTab('Sản phẩm', 0), _buildTab('Topping', 1)]),
                          ),
                          const SizedBox(width: 16),
                          Container(
                            width: 250, height: 48, padding: const EdgeInsets.symmetric(horizontal: 16),
                            decoration: BoxDecoration(color: AppTheme.sidebarBackground, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.grey.shade300)),
                            child: Row(children: [
                              const Icon(Icons.search, color: Colors.grey),
                              const SizedBox(width: 8),
                              Expanded(child: TextField(onChanged: (val) => setState(() { _searchQuery = val; _currentPage = 1; }), decoration: const InputDecoration(hintText: 'Tìm kiếm...', border: InputBorder.none))),
                            ]),
                          ),
                          const SizedBox(width: 16),
                          GestureDetector(
                            onTap: () => _showAddPopup(context),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                              decoration: BoxDecoration(color: AppTheme.greenHighlight, borderRadius: BorderRadius.circular(12)),
                              child: Row(children: const [Icon(Icons.add_circle_outline, size: 18, color: Colors.white), SizedBox(width: 8), Text('THÊM MỚI', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white))]),
                            ),
                          ),
                        ],
                      )
                    ],
                  ),
          const SizedBox(height: 40),
          Expanded(
            child: SingleChildScrollView(
              child: provider.isLoading ? const Center(child: Padding(padding: EdgeInsets.all(40), child: CircularProgressIndicator())) : _buildTable(paginatedList),
            ),
          ),
          const SizedBox(height: 16),
          _buildPagination(totalPages),
        ],
      ),
    );
  }

  Widget _buildTab(String title, int index) {
    bool isSelected = _selectedTab == index;
    return GestureDetector(
      onTap: () => setState(() { _selectedTab = index; _currentPage = 1; }),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        decoration: BoxDecoration(color: isSelected ? AppTheme.sidebarBackground.withOpacity(0.8) : Colors.transparent, borderRadius: BorderRadius.circular(24)),
        child: Text(title, style: TextStyle(fontWeight: isSelected ? FontWeight.bold : FontWeight.normal, color: isSelected ? AppTheme.darkBrown : AppTheme.lightBrown)),
      ),
    );
  }

  Widget _buildTable(List<dynamic> items) {
    if (items.isEmpty) return const Center(child: Padding(padding: EdgeInsets.all(40), child: Text('Không tìm thấy dữ liệu.')));
    return Container(
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
      child: Column(children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Row(children: [
            Expanded(flex: 3, child: Text(_selectedTab == 0 ? 'SẢN PHẨM' : 'TOPPING', style: const TextStyle(color: AppTheme.lightBrown, fontSize: 12, fontWeight: FontWeight.bold))),
            if (_selectedTab == 0) const Expanded(flex: 1, child: Text('DANH MỤC', style: TextStyle(color: AppTheme.lightBrown, fontSize: 12, fontWeight: FontWeight.bold))),
            const Expanded(flex: 1, child: Text('GIÁ BÁN', style: TextStyle(color: AppTheme.lightBrown, fontSize: 12, fontWeight: FontWeight.bold))),
            const Expanded(flex: 1, child: Text('TRẠNG THÁI', style: TextStyle(color: AppTheme.lightBrown, fontSize: 12, fontWeight: FontWeight.bold))),
            const SizedBox(width: 120, child: Text('THAO TÁC', style: TextStyle(color: AppTheme.lightBrown, fontSize: 12, fontWeight: FontWeight.bold), textAlign: TextAlign.center)),
          ]),
        ),
        Divider(height: 1, color: Colors.grey.withOpacity(0.2)),
        ...items.map((item) => _selectedTab == 0 ? _buildProductTableRow(item as Product) : _buildToppingTableRow(item as Topping)),
      ]),
    );
  }

  Widget _buildPagination(int totalPages) {
    return PaginationWidget(
      currentPage: _currentPage,
      totalPages: totalPages,
      onPageChanged: (page) {
        setState(() => _currentPage = page);
      },
    );
  }

  Widget _buildProductTableRow(Product p) {
    String category = 'Trà sữa'; Color catColor = Colors.green[100]!; Color catTextColor = AppTheme.greenHighlight;
    if (p.categoryId == 2) { category = 'Trà hoa quả'; catColor = Colors.orange[100]!; catTextColor = Colors.orange[800]!; }
    else if (p.categoryId == 3) { category = 'Cà phê'; catColor = Colors.brown[100]!; catTextColor = Colors.brown[800]!; }
    else if (p.categoryId == 4) { category = 'Đồ ăn nhẹ'; catColor = Colors.amber[100]!; catTextColor = Colors.amber[800]!; }
    return Column(children: [
      _buildRow(name: p.name, subtitle: p.description ?? '', category: category, catColor: catColor, catTextColor: catTextColor, price: _formatCurrency(p.basePrice), isAvailable: p.status == 1, imageUrl: p.image ?? '', onEdit: () => _showAddPopup(context, item: p), onDelete: () => _showDeleteConfirmation(context, p)),
      Divider(height: 1, color: Colors.grey.withOpacity(0.2)),
    ]);
  }

  Widget _buildToppingTableRow(Topping t) {
    return Column(children: [
      _buildRow(name: t.name, subtitle: t.description ?? '', price: _formatCurrency(t.price), isAvailable: t.status == 1, imageUrl: t.image ?? '', onEdit: () => _showAddPopup(context, item: t), onDelete: () => _showDeleteConfirmation(context, t)),
      Divider(height: 1, color: Colors.grey.withOpacity(0.2)),
    ]);
  }

  Widget _buildRow({required String name, required String subtitle, String? category, Color? catColor, Color? catTextColor, required String price, required bool isAvailable, String imageUrl = '', VoidCallback? onEdit, VoidCallback? onDelete}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      child: Row(children: [
        Expanded(flex: 3, child: Row(children: [
          ClipRRect(borderRadius: BorderRadius.circular(8), child: imageUrl.isNotEmpty ? Image.network('${ApiConfig.baseUrl}${imageUrl.startsWith('/') ? '' : '/'}$imageUrl', width: 48, height: 48, fit: BoxFit.cover, errorBuilder: (c, e, s) => Container(width: 48, height: 48, color: AppTheme.creamBackground, child: const Icon(Icons.broken_image, size: 20))) : Container(width: 48, height: 48, color: AppTheme.creamBackground, child: const Icon(Icons.image_outlined, size: 20))),
          const SizedBox(width: 16),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppTheme.darkBrown)), const SizedBox(height: 4), Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: AppTheme.lightBrown, fontSize: 12))])),
        ])),
        if (_selectedTab == 0) Expanded(flex: 1, child: Align(alignment: Alignment.centerLeft, child: Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4), decoration: BoxDecoration(color: catColor, borderRadius: BorderRadius.circular(8)), child: Text(category ?? '', style: TextStyle(color: catTextColor, fontSize: 12, fontWeight: FontWeight.bold))))),
        Expanded(flex: 1, child: Text(price, style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.darkBrown))),
        Expanded(flex: 1, child: Row(children: [CircleAvatar(radius: 4, backgroundColor: isAvailable ? AppTheme.greenHighlight : Colors.red), const SizedBox(width: 8), Text(isAvailable ? 'Còn hàng' : 'Hết hàng', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: isAvailable ? AppTheme.greenHighlight : Colors.red))])),
        SizedBox(width: 120, child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [IconButton(icon: const Icon(Icons.edit, size: 20, color: Colors.blue), onPressed: onEdit), IconButton(icon: const Icon(Icons.delete, size: 20, color: Colors.red), onPressed: onDelete)])),
      ]),
    );
  }

  void _showDeleteConfirmation(BuildContext context, dynamic item) {
    String name = item.name ?? '';
    showDialog(context: context, builder: (context) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Text('Xác nhận xóa', style: TextStyle(fontWeight: FontWeight.bold)),
      content: Text('Bạn có chắc chắn muốn xóa ${_selectedTab == 0 ? 'sản phẩm' : 'topping'} "$name" không?'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('HỦY', style: TextStyle(color: AppTheme.lightBrown))),
        ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.red), onPressed: () async {
          Navigator.pop(context);
          if (_selectedTab == 0) {
            await context.read<InventoryProvider>().deleteProduct((item as Product).id);
          } else {
            await context.read<InventoryProvider>().deleteTopping((item as Topping).id);
          }
        }, child: const Text('XÓA', style: TextStyle(color: Colors.white))),
      ],
    ));
  }

  void _showAddPopup(BuildContext context, {dynamic item}) {
    final bool isEdit = item != null; final bool isProduct = _selectedTab == 0;
    final nameCtrl = TextEditingController(text: isEdit ? item.name : '');
    String initialPrice = '';
    if (isEdit) { double p = (isProduct ? (item as Product).basePrice : (item as Topping).price); initialPrice = p % 1 == 0 ? p.toInt().toString() : p.toString(); }
    final priceCtrl = TextEditingController(text: initialPrice);
    final descCtrl = TextEditingController(text: isEdit ? (item.description ?? '') : '');
    String selectedCategory = 'Trà sữa';
    if (isEdit && isProduct) { Map<int, String> revMap = {1: 'Trà sữa', 2: 'Trà hoa quả', 3: 'Cà phê', 4: 'Đồ ăn nhẹ'}; selectedCategory = revMap[(item as Product).categoryId] ?? 'Trà sữa'; }
    int status = isEdit ? (isProduct ? (item as Product).status : (item as Topping).status) : 1;
    List<Map<String, dynamic>> localRecipes = isEdit ? List<Map<String, dynamic>>.from((isProduct ? (item as Product).recipes : (item as Topping).recipes)?.map((e) {
      var map = Map<String, dynamic>.from(e);
      return {
        'ingredientId': int.tryParse(map['IngredientID']?.toString() ?? map['ingredientId']?.toString() ?? ''),
        'name': map['IngredientName']?.toString() ?? map['name']?.toString() ?? '',
        'unit': map['Unit']?.toString() ?? map['unit']?.toString() ?? '',
        'amount': double.tryParse(map['Amount']?.toString() ?? map['amount']?.toString() ?? '0') ?? 0.0,
      };
    }) ?? []) : [];
    XFile? selectedImage; bool isSaving = false;

    showDialog(context: context, builder: (context) => StatefulBuilder(builder: (context, setStateDialog) {
      Future<void> pickImage() async { final picker = ImagePicker(); final image = await picker.pickImage(source: ImageSource.gallery); if (image != null) setStateDialog(() => selectedImage = image); }
      return Dialog(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)), backgroundColor: AppTheme.creamBackground, child: Container(width: 900, padding: const EdgeInsets.all(40), child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(isEdit ? 'Sửa ${isProduct ? 'sản phẩm' : 'topping'}' : 'Thêm ${isProduct ? 'sản phẩm' : 'topping'} mới', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppTheme.greenHighlight)),
            const SizedBox(height: 8), const Text('Cập nhật thông tin chi tiết vào hệ thống', style: TextStyle(color: AppTheme.lightBrown)),
          ]),
          IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
        ]),
        const SizedBox(height: 40),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(flex: 3, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('TÊN ${isProduct ? 'SẢN PHẨM' : 'TOPPING'}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppTheme.lightBrown)),
            const SizedBox(height: 8), _buildTextField('Nhập tên...', controller: nameCtrl, autofocus: true),
            const SizedBox(height: 24),
            const Text('GIÁ BÁN (VNĐ)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppTheme.lightBrown)),
            const SizedBox(height: 8), _buildTextField('55000', suffix: 'VNĐ', controller: priceCtrl),
            const SizedBox(height: 24),
            if (isProduct) ...[
              const Text('DANH MỤC', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppTheme.lightBrown)),
              const SizedBox(height: 8),
              Row(children: ['Trà sữa', 'Trà hoa quả', 'Cà phê', 'Đồ ăn nhẹ'].map((cat) {
                bool isSel = selectedCategory == cat;
                return Padding(padding: const EdgeInsets.only(right: 8), child: ChoiceChip(label: Text(cat, style: TextStyle(color: isSel ? AppTheme.greenHighlight : AppTheme.darkBrown, fontWeight: FontWeight.bold)), selected: isSel, selectedColor: Colors.green[100], backgroundColor: AppTheme.sidebarBackground, onSelected: (val) { if (val) setStateDialog(() => selectedCategory = cat); }));
              }).toList()),
              const SizedBox(height: 24),
            ],
            const Text('MÔ TẢ', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppTheme.lightBrown)),
            const SizedBox(height: 8), _buildTextField('Mô tả chi tiết...', maxLines: 4, controller: descCtrl),
            const SizedBox(height: 24),
            const Text('CÔNG THỨC (Nguyên liệu trừ kho)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppTheme.lightBrown)),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: AppTheme.sidebarBackground.withOpacity(0.5), borderRadius: BorderRadius.circular(12)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ...localRecipes.asMap().entries.map((entry) {
                    int idx = entry.key;
                    var r = entry.value;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          Expanded(flex: 2, child: Builder(builder: (context) {
                            int? currentVal = r['ingredientId'] as int?;
                            return DropdownButtonFormField<int>(
                              initialValue: currentVal,
                              decoration: InputDecoration(isDense: true, contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8), border: OutlineInputBorder(borderRadius: BorderRadius.circular(8))),
                              items: () {
                                final seen = <int>{};
                                var list = context.read<WarehouseProvider>().ingredients.map((ing) {
                                  int id = int.tryParse(ing['IngredientID']?.toString() ?? '0') ?? 0;
                                  return DropdownMenuItem<int>(value: id, child: Text(ing['Name']?.toString() ?? ''));
                                }).where((item) => seen.add(item.value!)).toList();

                                if (currentVal != null && !seen.contains(currentVal)) {
                                  list.add(DropdownMenuItem<int>(value: currentVal, child: Text(r['name']?.toString() ?? 'Unknown')));
                                  seen.add(currentVal);
                                }
                                return list;
                              }(),
                              onChanged: (val) {
                                if (val != null) {
                                  var ing = context.read<WarehouseProvider>().ingredients.firstWhere((e) => (int.tryParse(e['IngredientID']?.toString() ?? '0') ?? 0) == val, orElse: () => null);
                                  if (ing != null) {
                                    setStateDialog(() { r['ingredientId'] = val; r['name'] = ing['Name']; r['unit'] = ing['Unit']; });
                                  }
                                }
                              },
                            );
                          })),
                          const SizedBox(width: 8),
                          Expanded(flex: 1, child: TextFormField(
                            initialValue: r['amount'].toString(),
                            decoration: InputDecoration(isDense: true, contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8), border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)), suffixText: r['unit']),
                            keyboardType: TextInputType.number,
                            onChanged: (val) => r['amount'] = double.tryParse(val) ?? 0,
                          )),
                          IconButton(icon: const Icon(Icons.remove_circle, color: Colors.red), onPressed: () => setStateDialog(() => localRecipes.removeAt(idx))),
                        ],
                      ),
                    );
                  }),
                  TextButton.icon(onPressed: () => setStateDialog(() => localRecipes.add({'ingredientId': null, 'name': '', 'unit': '', 'amount': 0.0})), icon: const Icon(Icons.add), label: const Text('Thêm nguyên liệu')),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Row(children: [const Text('TRẠNG THÁI:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppTheme.lightBrown)), Switch(value: status == 1, activeThumbColor: AppTheme.greenHighlight, onChanged: (v) => setStateDialog(() => status = v ? 1 : 0)), Text(status == 1 ? 'Còn hàng' : 'Hết hàng', style: TextStyle(fontWeight: FontWeight.bold, color: status == 1 ? AppTheme.greenHighlight : Colors.red))]),
            const SizedBox(height: 40),
            Row(children: [
              Expanded(flex: 2, child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: AppTheme.greenHighlight, padding: const EdgeInsets.symmetric(vertical: 20), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))), onPressed: isSaving ? null : () async {
                if (nameCtrl.text.isEmpty || priceCtrl.text.isEmpty) return;
                setStateDialog(() => isSaving = true);
                try {
                  String recipesJson = jsonEncode(localRecipes.where((r) => r['ingredientId'] != null && r['amount'] > 0).toList());
                  if (isProduct) {
                    Map<String, int> catMap = {'Trà sữa': 1, 'Trà hoa quả': 2, 'Cà phê': 3, 'Đồ ăn nhẹ': 4};
                    if (isEdit) {
                      await context.read<InventoryProvider>().updateProduct(productId: (item as Product).id, categoryId: catMap[selectedCategory]!, name: nameCtrl.text, price: priceCtrl.text, description: descCtrl.text, status: status, recipes: recipesJson, image: selectedImage);
                    } else {
                      await context.read<InventoryProvider>().createProduct(categoryId: catMap[selectedCategory]!, name: nameCtrl.text, price: priceCtrl.text, description: descCtrl.text, status: status, recipes: recipesJson, image: selectedImage);
                    }
                  } else {
                    if (isEdit) {
                      await context.read<InventoryProvider>().updateTopping(toppingId: (item as Topping).id, name: nameCtrl.text, price: priceCtrl.text, description: descCtrl.text, status: status, recipes: recipesJson, image: selectedImage);
                    } else {
                      await context.read<InventoryProvider>().createTopping(name: nameCtrl.text, price: priceCtrl.text, description: descCtrl.text, status: status, recipes: recipesJson, image: selectedImage);
                    }
                  }
                  Navigator.pop(context); ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Lưu thành công!')));
                } catch (e) { ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Lỗi: $e'))); } finally { setStateDialog(() => isSaving = false); }
              }, child: isSaving ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) : const Text('LƯU THÔNG TIN', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)))),
              const SizedBox(width: 12),
              TextButton(onPressed: () => Navigator.pop(context), child: const Text('HỦY', style: TextStyle(color: AppTheme.greenHighlight, fontWeight: FontWeight.bold))),
            ])
          ])),
          const SizedBox(width: 40),
          Expanded(flex: 2, child: Column(children: [
            GestureDetector(onTap: pickImage, child: Container(width: double.infinity, height: 250, decoration: BoxDecoration(color: AppTheme.sidebarBackground.withOpacity(0.5), borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.green.withOpacity(0.3)), image: selectedImage != null ? DecorationImage(image: kIsWeb ? NetworkImage(selectedImage!.path) as ImageProvider : FileImage(File(selectedImage!.path)), fit: BoxFit.cover) : (isEdit && item.image != null) ? DecorationImage(image: NetworkImage('$baseUrl${item.image}'), fit: BoxFit.cover) : null), child: (selectedImage == null && (!isEdit || item.image == null)) ? Column(mainAxisAlignment: MainAxisAlignment.center, children: const [Icon(Icons.add_a_photo, color: AppTheme.greenHighlight, size: 32), SizedBox(height: 16), Text('Tải ảnh lên', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.darkBrown))]) : null)),
            const SizedBox(height: 24),
            Container(width: double.infinity, padding: const EdgeInsets.all(20), decoration: BoxDecoration(color: Colors.green[50], borderRadius: BorderRadius.circular(16)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Xem trước hiển thị', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.greenHighlight)),
              const SizedBox(height: 16),
              Container(decoration: BoxDecoration(color: AppTheme.sidebarBackground, borderRadius: BorderRadius.circular(12), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)]), child: Column(children: [
                ClipRRect(borderRadius: const BorderRadius.vertical(top: Radius.circular(12)), child: selectedImage != null ? (kIsWeb ? Image.network(selectedImage!.path, height: 120, width: double.infinity, fit: BoxFit.cover) : Image.file(File(selectedImage!.path), height: 120, width: double.infinity, fit: BoxFit.cover)) : (isEdit && item.image != null) ? Image.network('$baseUrl${item.image!.startsWith('/') ? '' : '/'}${item.image}', height: 120, width: double.infinity, fit: BoxFit.cover, errorBuilder: (c, e, s) => Container(height: 120, color: AppTheme.sidebarBackground)) : Container(height: 120, color: AppTheme.sidebarBackground)),
                Padding(padding: const EdgeInsets.all(12), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(nameCtrl.text.isEmpty ? 'Tên món' : nameCtrl.text, style: const TextStyle(fontWeight: FontWeight.bold)), Text(priceCtrl.text.isEmpty ? '0đ' : '${priceCtrl.text}đ', style: const TextStyle(color: AppTheme.greenHighlight, fontWeight: FontWeight.bold))])),
              ]))
            ]))
          ]))
        ])
      ]))));
    }));
  }

  Widget _buildTextField(String hint, {String? suffix, int maxLines = 1, TextEditingController? controller, bool autofocus = false}) {
    return Container(decoration: BoxDecoration(color: AppTheme.sidebarBackground.withOpacity(0.5), borderRadius: BorderRadius.circular(12)), child: TextField(controller: controller, maxLines: maxLines, autofocus: autofocus, decoration: InputDecoration(hintText: hint, border: InputBorder.none, contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16), suffixIcon: suffix != null ? Padding(padding: const EdgeInsets.only(right: 16, top: 16), child: Text(suffix, style: const TextStyle(fontWeight: FontWeight.bold))) : null)));
  }
}
