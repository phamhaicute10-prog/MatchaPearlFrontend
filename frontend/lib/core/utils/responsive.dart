import 'package:flutter/material.dart';

class Responsive extends StatelessWidget {
  final Widget mobile;
  final Widget tablet;

  const Responsive({
    super.key,
    required this.mobile,
    required this.tablet,
  });

  // Kích thước chuẩn để phân loại
  static bool isMobile(BuildContext context) =>
      MediaQuery.of(context).size.width < 650;

  static bool isTablet(BuildContext context) =>
      MediaQuery.of(context).size.width >= 650;

  @override
  Widget build(BuildContext context) {
    final Size size = MediaQuery.of(context).size;
    // Nếu màn hình rộng hơn 650px thì dùng Tablet, ngược lại dùng Mobile
    if (size.width >= 650) {
      return tablet;
    } else {
      return mobile;
    }
  }
}
