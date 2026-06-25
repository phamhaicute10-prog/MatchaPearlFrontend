import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../core/app_theme.dart';
import '../../../core/api_config.dart';
import '../logic/cart_provider.dart';
import '../../rewards/logic/reward_provider.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final NumberFormat _currencyFormat = NumberFormat.currency(locale: 'vi_VN', symbol: 'đ');
  String _orderType = 'Giao hàng'; // Giao hàng, Đến lấy
  final TextEditingController _addressController = TextEditingController(text: '123 Đường Tôn Đức Thắng, Quận 1');
  Map<String, dynamic>? _selectedVoucher;

  double _discountAmount = 0.0;
  double _finalAmount = 0.0;
  bool _isCalculating = false;
  late CartProvider _cartProvider;

  @override
  void initState() {
    super.initState();
    _cartProvider = context.read<CartProvider>();
    _cartProvider.addListener(_onCartChanged);
    
    // Tải danh sách voucher nếu chưa tải
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<RewardProvider>().fetchData();
      _calculateDiscount();
    });
  }

  @override
  void dispose() {
    _cartProvider.removeListener(_onCartChanged);
    _addressController.dispose();
    super.dispose();
  }

  void _onCartChanged() {
    _calculateDiscount();
  }

  Future<void> _calculateDiscount() async {
    final cart = context.read<CartProvider>();
    if (cart.items.isEmpty) {
      if (mounted) setState(() { _discountAmount = 0.0; _finalAmount = 0.0; });
      return;
    }

    if (mounted) setState(() => _isCalculating = true);

    try {
      final itemsPayload = cart.items.map((item) {
        return {
          'productId': item.productId,
          'sugarLevel': item.sugarLevel,
          'iceLevel': item.iceLevel,
          'quantity': item.quantity,
          'toppings': item.toppings.map((t) => {'toppingId': t['id']}).toList(),
        };
      }).toList();

      int? voucherId;
      if (_selectedVoucher != null) {
        voucherId = int.tryParse(_selectedVoucher!['VoucherID']?.toString() ?? '');
      }

      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/api/orders/calculate'),
        headers: ApiConfig.headers,
        body: jsonEncode({
          'items': itemsPayload,
          'voucherId': voucherId,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true && mounted) {
          setState(() {
            _discountAmount = double.parse(data['discountAmount'].toString());
            _finalAmount = double.parse(data['finalTotalAmount'].toString());
          });
        }
      }
    } catch (e) {
      debugPrint('Lỗi tính toán giảm giá: $e');
    } finally {
      if (mounted) setState(() => _isCalculating = false);
    }
  }

  void _showVoucherPicker() {
    final myVouchers = context.read<RewardProvider>().myVouchers.where((v) => v['Status'] == 'Chưa dùng').toList();
    if (myVouchers.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Bạn chưa có mã giảm giá nào')));
      return;
    }

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) {
        return Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Chọn mã giảm giá', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              Expanded(
                child: ListView.builder(
                  itemCount: myVouchers.length,
                  itemBuilder: (ctx, index) {
                    final v = myVouchers[index];
                    final title = v['Title']?.isNotEmpty == true ? v['Title'] : 'Mã: ${v['Code']}';
                    return ListTile(
                      leading: const Icon(Icons.local_offer, color: AppTheme.primaryGreen),
                      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text(v['DiscountType'] == 'PERCENTAGE' ? 'Giảm ${v['DiscountValue']}%' : 'Giảm ${_currencyFormat.format(double.tryParse(v['DiscountValue'].toString()) ?? 0)}'),
                      onTap: () {
                        setState(() { _selectedVoucher = v; });
                        _calculateDiscount();
                        Navigator.pop(ctx);
                      },
                    );
                  },
                ),
              ),
              if (_selectedVoucher != null)
                TextButton(
                  onPressed: () {
                    setState(() { _selectedVoucher = null; });
                    _calculateDiscount();
                    Navigator.pop(ctx);
                  },
                  child: const Text('Bỏ chọn mã', style: TextStyle(color: AppTheme.errorRed)),
                )
            ],
          ),
        );
      }
    );
  }

  void _handleCheckout(CartProvider cart) async {
    if (cart.items.isEmpty) return;

    final success = await cart.checkout(_orderType, _addressController.text, 'COD', _selectedVoucher?['CustomerVoucherID']);
    
    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Đặt hàng thành công!'), backgroundColor: AppTheme.primaryGreen),
      );
      Navigator.pop(context); // Quay lại trang trước
    } else if (cart.checkoutError != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(cart.checkoutError!), backgroundColor: AppTheme.errorRed),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.creamBackground,
      appBar: AppBar(
        title: const Text('Giỏ hàng của bạn'),
        centerTitle: true,
      ),
      body: Consumer<CartProvider>(
        builder: (context, cart, child) {
          if (cart.items.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.shopping_cart_outlined, size: 80, color: Colors.grey),
                  SizedBox(height: 16),
                  Text('Giỏ hàng trống', style: TextStyle(fontSize: 18, color: Colors.grey)),
                ],
              ),
            );
          }

          final shippingFee = _orderType == 'Giao hàng' ? 15000.0 : 0.0;
          final totalPay = (_finalAmount > 0 ? _finalAmount : cart.totalAmount) + shippingFee;

          return Column(
            children: [
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: cart.items.length,
                  itemBuilder: (context, index) {
                    final item = cart.items[index];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))],
                      ),
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: item.image.isNotEmpty 
                                ? Image.network('${ApiConfig.baseUrl}${item.image.startsWith('/') ? '' : '/'}${item.image}', width: 80, height: 80, fit: BoxFit.cover, errorBuilder: (_,_,_) => Container(width: 80, height: 80, color: AppTheme.cardCream, child: const Icon(Icons.local_cafe, color: AppTheme.lightGreen)))
                                : Container(width: 80, height: 80, color: AppTheme.cardCream, child: const Icon(Icons.local_cafe, color: AppTheme.lightGreen)),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(item.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppTheme.darkText), maxLines: 2, overflow: TextOverflow.ellipsis),
                                const SizedBox(height: 4),
                                if (item.sugarLevel != '-' && item.iceLevel != '-')
                                  Text('Đường: ${item.sugarLevel} - Đá: ${item.iceLevel}', style: const TextStyle(fontSize: 12, color: AppTheme.lightText)),
                                if (item.toppings.isNotEmpty)
                                  Text('+ ${item.toppings.map((e) => e['name']).join(", ")}', style: const TextStyle(fontSize: 12, color: AppTheme.lightText, fontStyle: FontStyle.italic)),
                                const SizedBox(height: 4),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(_currencyFormat.format(item.subTotal), style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primaryGreen, fontSize: 16)),
                                    Row(
                                      children: [
                                        IconButton(
                                          icon: const Icon(Icons.remove_circle_outline, color: Colors.grey),
                                          onPressed: () => cart.updateQuantity(index, item.quantity - 1),
                                          constraints: const BoxConstraints(),
                                          padding: const EdgeInsets.symmetric(horizontal: 4),
                                        ),
                                        Text('${item.quantity}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                        IconButton(
                                          icon: const Icon(Icons.add_circle_outline, color: AppTheme.primaryGreen),
                                          onPressed: () => cart.updateQuantity(index, item.quantity + 1),
                                          constraints: const BoxConstraints(),
                                          padding: const EdgeInsets.symmetric(horizontal: 4),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              // Vùng thanh toán
              SafeArea(
                bottom: true,
                child: Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 20, offset: const Offset(0, -5))],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                    // Hình thức nhận hàng
                    Row(
                      children: [
                        Expanded(
                          child: RadioListTile<String>(
                            title: const Text('Giao hàng', style: TextStyle(fontSize: 14)),
                            value: 'Giao hàng',
                            groupValue: _orderType,
                            activeColor: AppTheme.primaryGreen,
                            contentPadding: EdgeInsets.zero,
                            onChanged: (val) => setState(() => _orderType = val!),
                          ),
                        ),
                        Expanded(
                          child: RadioListTile<String>(
                            title: const Text('Đến lấy', style: TextStyle(fontSize: 14)),
                            value: 'Tại chỗ',
                            groupValue: _orderType,
                            activeColor: AppTheme.primaryGreen,
                            contentPadding: EdgeInsets.zero,
                            onChanged: (val) => setState(() => _orderType = val!),
                          ),
                        ),
                      ],
                    ),
                    if (_orderType == 'Giao hàng')
                      TextField(
                        controller: _addressController,
                        decoration: const InputDecoration(
                          hintText: 'Nhập địa chỉ giao hàng',
                          prefixIcon: Icon(Icons.location_on, color: AppTheme.errorRed),
                        ),
                      ),
                    const SizedBox(height: 16),
                    // Chọn Voucher
                    InkWell(
                      onTap: _showVoucherPicker,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        decoration: BoxDecoration(
                          border: Border.all(color: AppTheme.primaryGreen),
                          borderRadius: BorderRadius.circular(12),
                          color: AppTheme.primaryGreen.withOpacity(0.05)
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.local_offer, color: AppTheme.primaryGreen),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                _selectedVoucher != null ? (_selectedVoucher!['Title']?.isNotEmpty == true ? _selectedVoucher!['Title'] : 'Mã: ${_selectedVoucher!['Code']}') : 'Chọn hoặc nhập mã khuyến mãi',
                                style: TextStyle(color: _selectedVoucher != null ? AppTheme.primaryGreen : AppTheme.lightText, fontWeight: FontWeight.bold),
                              ),
                            ),
                            const Icon(Icons.chevron_right, color: Colors.grey)
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Tóm tắt đơn hàng
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Tạm tính:', style: TextStyle(color: AppTheme.lightText)),
                        Text(_currencyFormat.format(cart.totalAmount), style: const TextStyle(color: AppTheme.darkText, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    if (_orderType == 'Giao hàng')
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Phí giao hàng:', style: TextStyle(color: AppTheme.lightText)),
                          Text(_currencyFormat.format(shippingFee), style: const TextStyle(color: AppTheme.darkText, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    if (_discountAmount > 0)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Giảm giá Voucher:', style: TextStyle(color: AppTheme.lightText)),
                          Text('-${_currencyFormat.format(_discountAmount)}', style: const TextStyle(color: AppTheme.errorRed, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    const Divider(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Tổng cộng:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.darkText)),
                        Text(_currencyFormat.format(totalPay), style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: AppTheme.primaryGreen)),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: cart.isCheckingOut ? null : () => _handleCheckout(cart),
                        child: cart.isCheckingOut
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text('Tiến hành thanh toán', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      ),
                    )
                  ],
                ),
              ))
            ],
          );
        },
      ),
    );
  }
}
