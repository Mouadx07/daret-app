import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import '../../shared/widgets.dart';
import 'darets_repository.dart';
import 'models.dart';

/// Écran 8 : Scan caméra QR et vérification d'un reçu (F-22).
class VerifyReceiptScreen extends ConsumerStatefulWidget {
  const VerifyReceiptScreen({super.key});

  @override
  ConsumerState<VerifyReceiptScreen> createState() => _VerifyReceiptScreenState();
}

class _VerifyReceiptScreenState extends ConsumerState<VerifyReceiptScreen> {
  final _code = TextEditingController();
  bool _loading = false;
  bool _cameraActive = true;
  Receipt? _receipt;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _verify([String? scanned]) async {
    final target = (scanned ?? _code.text).trim();
    if (target.isEmpty || _loading) return;
    if (scanned != null) _code.text = scanned;
    setState(() => _loading = true);
    Receipt? res;
    final ok = await runAction(context, () async {
      res = await ref.read(repoProvider).verifyReceipt(target);
    });
    if (mounted) {
      setState(() {
        _loading = false;
        if (ok) _receipt = res;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F172A),
        foregroundColor: Colors.white,
        title: const Text('Vérifier un reçu', style: TextStyle(color: Colors.white)),
        actions: [
          IconButton(
            tooltip: _cameraActive ? 'Désactiver caméra' : 'Activer caméra',
            onPressed: () => setState(() => _cameraActive = !_cameraActive),
            icon: Icon(_cameraActive ? Icons.videocam_off_outlined : Icons.videocam_outlined, color: Colors.white),
          ),
        ],
      ),
      body: Column(
        children: [
          const SizedBox(height: 8),
          const Text(
            'Placez le QR code dans le cadre',
            style: TextStyle(color: Colors.white70, fontSize: 13),
          ),
          Expanded(
            child: Center(
              child: SizedBox(
                width: 220,
                height: 220,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (_cameraActive)
                        MobileScanner(
                          onDetect: (capture) {
                            final code = capture.barcodes.firstOrNull?.rawValue;
                            if (code != null && code.isNotEmpty) {
                              _verify(code);
                            }
                          },
                          errorBuilder: (_, __) => const Center(
                            child: Text(
                              'Caméra indisponible\nUtilisez la saisie ci-dessous',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: Colors.white54, fontSize: 12),
                            ),
                          ),
                        ),
                      CustomPaint(
                        painter: _ScannerFramePainter(),
                        child: Center(
                          child: Container(
                            height: 2,
                            margin: const EdgeInsets.symmetric(horizontal: 20),
                            color: kSaffron,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
            decoration: BoxDecoration(
              color: Theme.of(context).cardTheme.color ?? Colors.white,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _code,
                        decoration: const InputDecoration(hintText: 'Code reçu (ex. RC-2026-00412)'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    SizedBox(
                      width: 105,
                      child: FilledButton(
                        onPressed: _loading ? null : () => _verify(),
                        child: Text(_loading ? '...' : 'Vérifier'),
                      ),
                    ),
                  ],
                ),
                if (_receipt != null) ...[
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: const BoxDecoration(color: kEmeraldSoft, shape: BoxShape.circle),
                        child: const Icon(Icons.check, color: kEmerald),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Reçu valide',
                                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                            Text(
                              '${_receipt!.codeRecu} · ${formatMad(_receipt!.montant)} · ${_receipt!.membreNom}',
                              style: const TextStyle(fontSize: 12, color: kTextMuted),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ScannerFramePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = kSaffron
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    const len = 34.0;
    canvas.drawPath(Path()..moveTo(0, len)..lineTo(0, 0)..lineTo(len, 0), p);
    canvas.drawPath(Path()..moveTo(size.width - len, 0)..lineTo(size.width, 0)..lineTo(size.width, len), p);
    canvas.drawPath(Path()..moveTo(0, size.height - len)..lineTo(0, size.height)..lineTo(len, size.height), p);
    canvas.drawPath(
        Path()..moveTo(size.width - len, size.height)..lineTo(size.width, size.height)..lineTo(size.width, size.height - len),
        p);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
