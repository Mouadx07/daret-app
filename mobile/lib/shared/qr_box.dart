import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../core/theme.dart';

/// QR code sur fond blanc, conservé en mode sombre : nécessaire à la lecture.
class QrBox extends StatelessWidget {
  final String data;
  final double size;
  const QrBox({super.key, required this.data, this.size = 164});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: EdgeInsets.all(size * 0.06),
      decoration: BoxDecoration(
        color: c.onMajorelle,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: c.border),
      ),
      child: QrImageView(data: data, size: size, padding: EdgeInsets.zero),
    );
  }
}
