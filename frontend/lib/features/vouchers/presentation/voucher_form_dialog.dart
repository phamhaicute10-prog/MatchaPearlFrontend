import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/app_theme.dart';
import '../../auth/logic/auth_provider.dart';
import '../../pos_menu/logic/pos_provider.dart';
import '../logic/voucher_provider.dart';
import '../data/voucher_model.dart';

class VoucherFormDialog extends StatefulWidget {
  final Voucher? voucher;

  const VoucherFormDialog({super.key, this.voucher});

  @override
  State<VoucherFormDialog> createState() => _VoucherFormDialogState();
}

class _VoucherFormDialogState extends State<VoucherFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _codeCtrl;
  late TextEditingController _descCtrl;
  late TextEditingController _valCtrl;
  late TextEditingController _buyCtrl;
  late TextEditingController _getCtrl;

  String _discountType = 'PERCENTAGE';
  int? _targetCategoryId;

  @override
  void initState() {
    super.initState();
    _codeCtrl = TextEditingController(text: widget.voucher?.code ?? '');
    _descCtrl = TextEditingController(text: widget.voucher?.description ?? '');
    _valCtrl = TextEditingController(text: widget.voucher?.discountValue?.toInt().toString() ?? '');
    _buyCtrl = TextEditingController(text: widget.voucher?.buyQuantity?.toString() ?? '');
    _getCtrl = TextEditingController(text: widget.voucher?.getQuantity?.toString() ?? '');
    
    _discountType = widget.voucher?.discountType ?? 'PERCENTAGE';
    _targetCategoryId = widget.voucher?.targetCategoryId;
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = context.read<AuthProvider>();
      if (auth.currentUser != null) {
        context.read<PosProvider>().fetchInitialData();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: 500,
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  widget.voucher == null ? 'Thêm Mã Giảm Giá' : 'Sửa Mã Giảm Giá',
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.darkBrown),
                ),
                const SizedBox(height: 24),
                TextFormField(
                  controller: _codeCtrl,
                  autofocus: true,
                  decoration: const InputDecoration(labelText: 'Mã voucher (VD: GIAM10)'),
                  validator: (v) => v!.isEmpty ? 'Vui lòng nhập mã' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _descCtrl,
                  decoration: const InputDecoration(labelText: 'Mã mô tả'),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _discountType,
                  decoration: const InputDecoration(labelText: 'Loại giảm giá'),
                  items: const [
                    DropdownMenuItem(value: 'PERCENTAGE', child: Text('Giảm theo %')),
                    DropdownMenuItem(value: 'BUY_X_GET_Y', child: Text('Mua X Tặng Y (Cùng loại)')),
                    DropdownMenuItem(value: 'FREE_TOPPING', child: Text('Miễn phí Topping')),
                    DropdownMenuItem(value: 'FIXED_PRICE', child: Text('Đồng giá theo danh mục')),
                  ],
                  onChanged: (val) {
                    setState(() {
                      _discountType = val!;
                    });
                  },
                ),
                const SizedBox(height: 12),
                if (_discountType == 'PERCENTAGE' || _discountType == 'FIXED_PRICE')
                  TextFormField(
                    controller: _valCtrl,
                    decoration: InputDecoration(
                      labelText: _discountType == 'PERCENTAGE' ? 'Phần trăm giảm (%)' : 'Giá trị đồng giá (đ)',
                    ),
                    keyboardType: TextInputType.number,
                    validator: (v) => v!.isEmpty ? 'Vui lòng nhập giá trị' : null,
                  ),
                if (_discountType == 'BUY_X_GET_Y')
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _buyCtrl,
                          decoration: const InputDecoration(labelText: 'Số lượng Mua (X)'),
                          keyboardType: TextInputType.number,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: _getCtrl,
                          decoration: const InputDecoration(labelText: 'Số lượng Tặng (Y)'),
                          keyboardType: TextInputType.number,
                        ),
                      ),
                    ],
                  ),
                if (_discountType == 'FIXED_PRICE') ...[
                  const SizedBox(height: 12),
                  Consumer<PosProvider>(
                    builder: (context, pos, child) {
                      if (pos.categories.isEmpty) return const SizedBox();
                      return DropdownButtonFormField<int>(
                        initialValue: _targetCategoryId,
                        decoration: const InputDecoration(labelText: 'Danh mục áp dụng'),
                        items: pos.categories.map((c) {
                          return DropdownMenuItem<int>(
                            value: c.id,
                            child: Text(c.name),
                          );
                        }).toList(),
                        onChanged: (val) => setState(() => _targetCategoryId = val),
                        validator: (v) => v == null ? 'Chọn danh mục' : null,
                      );
                    }
                  ),
                ],
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Hủy'),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton(
                      onPressed: () async {
                        if (_formKey.currentState!.validate()) {
                          final provider = context.read<VoucherProvider>();
                          
                          final newVoucher = Voucher(
                            id: widget.voucher?.id ?? 0,
                            code: _codeCtrl.text.toUpperCase(),
                            description: _descCtrl.text,
                            discountType: _discountType,
                            discountValue: _valCtrl.text.isNotEmpty ? double.tryParse(_valCtrl.text) : null,
                            buyQuantity: _buyCtrl.text.isNotEmpty ? int.tryParse(_buyCtrl.text) : null,
                            getQuantity: _getCtrl.text.isNotEmpty ? int.tryParse(_getCtrl.text) : null,
                            targetCategoryId: _targetCategoryId,
                            status: widget.voucher?.status ?? 1,
                          );

                          try {
                            if (widget.voucher == null) {
                              await provider.addVoucher(newVoucher);
                            } else {
                              await provider.updateVoucher(newVoucher);
                            }
                            Navigator.pop(context);
                          } catch (e) {
                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
                          }
                        }
                      },
                      style: ElevatedButton.styleFrom(backgroundColor: AppTheme.greenHighlight, foregroundColor: Colors.white),
                      child: const Text('Lưu'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
