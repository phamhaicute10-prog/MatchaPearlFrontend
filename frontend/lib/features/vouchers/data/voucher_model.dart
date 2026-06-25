class Voucher {
  final int id;
  final String code;
  final String description;
  final String discountType; // PERCENTAGE, BUY_X_GET_Y, FREE_TOPPING, FIXED_PRICE
  final double? discountValue;
  final int? buyQuantity;
  final int? getQuantity;
  final int? targetCategoryId;
  final int status;

  Voucher({
    required this.id,
    required this.code,
    required this.description,
    required this.discountType,
    this.discountValue,
    this.buyQuantity,
    this.getQuantity,
    this.targetCategoryId,
    required this.status,
  });

  factory Voucher.fromJson(Map<String, dynamic> json) {
    return Voucher(
      id: json['VoucherID'] ?? 0,
      code: json['Code'] ?? '',
      description: json['Description'] ?? '',
      discountType: json['DiscountType'] ?? 'PERCENTAGE',
      discountValue: json['DiscountValue'] != null ? double.parse(json['DiscountValue'].toString()) : null,
      buyQuantity: json['BuyQuantity'],
      getQuantity: json['GetQuantity'],
      targetCategoryId: json['TargetCategoryID'],
      status: json['Status'] ?? 1,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'code': code,
      'description': description,
      'discountType': discountType,
      'discountValue': discountValue,
      'buyQuantity': buyQuantity,
      'getQuantity': getQuantity,
      'targetCategoryId': targetCategoryId,
      'status': status,
    };
  }
}
