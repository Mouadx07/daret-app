import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../core/api_error.dart';
import '../../core/format.dart';
import '../../core/theme.dart';
import '../../shared/amount_text.dart';
import '../../shared/app_card.dart';
import '../../shared/buttons.dart';
import '../../shared/form_fields.dart';
import '../../shared/icon_circle_button.dart';
import '../../shared/screen_header.dart';
import '../../shared/status.dart';
import '../../shared/ticket_card.dart';
import 'darets_repository.dart';
import 'models.dart';

/// Vérification d'un reçu : scan du QR code ou saisie du code (F-22).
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
  String? _error;

  /// Dernier code vérifié : évite de relancer la requête à chaque image du scanner.
  String? _lastChecked;

  /// Résultat (valide ou non), amené à l'écran une fois la vérification faite.
  final _resultKey = GlobalKey();

  void _revealResult() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctx = _resultKey.currentContext;
      if (ctx == null || !mounted) return;
      Scrollable.ensureVisible(
        ctx,
        alignment: 0.1,
        duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
      );
    });
  }

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _verify([String? scanned]) async {
    final target = (scanned ?? _code.text).trim().toUpperCase();
    if (target.isEmpty || _loading) return;
    if (scanned != null) {
      if (target == _lastChecked) return;
      _code.text = target;
    }
    _lastChecked = target;
    FocusScope.of(context).unfocus();
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final res = await ref.read(repoProvider).verifyReceipt(target);
      if (!mounted) return;
      HapticFeedback.lightImpact();
      setState(() => _receipt = res);
    } catch (e) {
      if (mounted) {
        setState(() {
          _receipt = null;
          _error = errorMessage(e);
        });
      }
    } finally {
      if (mounted) {
        setState(() => _loading = false);
        _revealResult();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final top = MediaQuery.paddingOf(context).top + 16;
    return Scaffold(
      body: ListView(
        padding: EdgeInsets.fromLTRB(16, top, 16, 24),
        children: [
          ScreenHeader(
            title: 'Vérifier un reçu',
            actions: [
              IconCircleButton(
                icon: _cameraActive ? Icons.videocam_off_outlined : Icons.videocam_outlined,
                tooltip: _cameraActive ? 'Couper la caméra' : 'Activer la caméra',
                onPressed: () => setState(() => _cameraActive = !_cameraActive),
              ),
            ],
          ),
          const SizedBox(height: 16),
          AppCard(
            radius: 28,
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
            child: Column(
              children: [
                Center(
                  child: SizedBox.square(
                    dimension: 236,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(22),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          ColoredBox(color: c.bg),
                          if (_cameraActive)
                            MobileScanner(
                              onDetect: (capture) {
                                final code = capture.barcodes.firstOrNull?.rawValue;
                                if (code != null && code.isNotEmpty) _verify(code);
                              },
                              errorBuilder: (_, __) => const _ScannerMessage(
                                icon: Icons.no_photography_outlined,
                                text: 'Caméra indisponible.\nSaisissez le code ci-dessous.',
                              ),
                            )
                          else
                            const _ScannerMessage(icon: Icons.videocam_off_outlined, text: 'Caméra coupée'),
                          CustomPaint(painter: _ScannerFramePainter(c.accentText)),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text('Placez le QR code du reçu dans le cadre', style: context.text.bodySmall),
              ],
            ),
          ),
          const SizedBox(height: 26),
          FormSection(
            title: 'Saisie manuelle',
            children: [
              LabeledField(
                label: 'Code du reçu',
                child: TextField(
                  controller: _code,
                  textCapitalization: TextCapitalization.characters,
                  autocorrect: false,
                  textInputAction: TextInputAction.search,
                  onSubmitted: (_) => _verify(),
                  style: const TextStyle(fontFeatures: AppFonts.tabular, fontWeight: FontWeight.w700),
                  decoration: const InputDecoration(
                    hintText: 'REC-XXXXXXXXXXXX',
                    prefixIcon: Icon(Icons.receipt_long_outlined, size: 20),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ActionButton(
            label: 'Vérifier le reçu',
            subtitle: 'Contrôle auprès du serveur Daret',
            loading: _loading,
            onPressed: () => _verify(),
          ),
          if (_error != null) ...[
            const SizedBox(height: 18),
            AppCard.info(
              key: _resultKey,
              color: c.dangerSoft,
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Icon(Icons.gpp_bad_outlined, color: c.danger, size: 22),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Reçu non vérifié', style: context.text.titleSmall!.copyWith(color: c.danger)),
                        const SizedBox(height: 2),
                        Text(_error!, style: context.text.bodySmall!.copyWith(color: c.danger)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (_receipt != null) ...[
            const SizedBox(height: 26),
            _ValidReceipt(key: _resultKey, receipt: _receipt!),
          ],
        ],
      ),
    );
  }
}

/// Reçu reconnu : montant et détails sur une carte ticket.
class _ValidReceipt extends StatelessWidget {
  final Receipt receipt;
  const _ValidReceipt({super.key, required this.receipt});

  @override
  Widget build(BuildContext context) {
    final r = receipt;
    return Semantics(
      liveRegion: true,
      child: TicketCard(
        rows: [
          TicketRow(label: 'Code', value: r.codeRecu, tabular: true),
          TicketRow(label: 'Daret', value: r.daretNom),
          TicketRow(label: 'Tour', value: '${r.cycleNumero}', tabular: true),
          TicketRow(label: 'Membre', value: r.membreNom),
          TicketRow(label: 'Payé le', value: formatDateTime(r.datePaiement), tabular: true),
        ],
        footer: Row(
          children: [
            const ToneIcon(Icons.verified_rounded, tone: PillTone.success),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Reçu valide', style: context.text.titleMedium),
                  const SizedBox(height: 2),
                  Text('Enregistré par Daret', style: context.text.bodySmall),
                ],
              ),
            ),
            AmountText(r.montant, size: 18),
          ],
        ),
      ),
    );
  }
}

class _ScannerMessage extends StatelessWidget {
  final IconData icon;
  final String text;
  const _ScannerMessage({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 28, color: context.colors.textFaint),
            const SizedBox(height: 8),
            Text(text, textAlign: TextAlign.center, style: context.text.bodySmall),
          ],
        ),
      );
}

/// Coins du cadre de visée.
class _ScannerFramePainter extends CustomPainter {
  final Color color;
  const _ScannerFramePainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    const len = 30.0;
    const i = 14.0;
    final w = size.width;
    final h = size.height;
    canvas.drawPath(
        Path()
          ..moveTo(i, i + len)
          ..lineTo(i, i)
          ..lineTo(i + len, i),
        p);
    canvas.drawPath(
        Path()
          ..moveTo(w - i - len, i)
          ..lineTo(w - i, i)
          ..lineTo(w - i, i + len),
        p);
    canvas.drawPath(
        Path()
          ..moveTo(i, h - i - len)
          ..lineTo(i, h - i)
          ..lineTo(i + len, h - i),
        p);
    canvas.drawPath(
        Path()
          ..moveTo(w - i - len, h - i)
          ..lineTo(w - i, h - i)
          ..lineTo(w - i, h - i - len),
        p);
  }

  @override
  bool shouldRepaint(covariant _ScannerFramePainter old) => old.color != color;
}
