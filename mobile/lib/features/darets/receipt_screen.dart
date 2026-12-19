import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import '../../shared/amount_text.dart';
import '../../shared/buttons.dart';
import '../../shared/icon_circle_button.dart';
import '../../shared/status.dart';
import '../../shared/ticket_card.dart';
import '../../shared/widgets.dart';
import 'darets_repository.dart';
import 'models.dart';

class ReceiptScreen extends ConsumerWidget {
  final int contributionId;
  const ReceiptScreen({super.key, required this.contributionId});

  Future<void> _exportPdf(Receipt r) async {
    final doc = pw.Document();
    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a5,
        build: (_) => pw.Padding(
          padding: const pw.EdgeInsets.all(24),
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.center,
            children: [
              pw.Text('DARET — REÇU DE COTISATION',
                  style: const pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 6),
              pw.Text('Paiement simulé • Payé', style: const pw.TextStyle(fontSize: 11)),
              pw.SizedBox(height: 18),
              // La police PDF standard n'a pas d'espace fine : espace insécable simple.
              pw.Text(formatMad(r.montant).replaceAll('\u202F', '\u00A0'),
                  style: const pw.TextStyle(fontSize: 26, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 18),
              pw.BarcodeWidget(
                barcode: pw.Barcode.qrCode(),
                data: r.codeRecu,
                width: 130,
                height: 130,
              ),
              pw.SizedBox(height: 16),
              pw.Divider(),
              pw.SizedBox(height: 8),
              pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [
                pw.Text('Code reçu :'),
                pw.Text(r.codeRecu, style: const pw.TextStyle(fontWeight: pw.FontWeight.bold)),
              ]),
              pw.SizedBox(height: 4),
              pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [
                pw.Text('Daret :'),
                pw.Text('${r.daretNom} (Tour ${r.cycleNumero})'),
              ]),
              pw.SizedBox(height: 4),
              pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [
                pw.Text('Membre :'),
                pw.Text(r.membreNom),
              ]),
              pw.SizedBox(height: 4),
              pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [
                pw.Text('Date :'),
                pw.Text(formatDateTime(r.datePaiement)),
              ]),
            ],
          ),
        ),
      ),
    );
    await Printing.layoutPdf(onLayout: (_) => doc.save(), name: '${r.codeRecu}.pdf');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(receiptProvider(contributionId));
    final pad = MediaQuery.paddingOf(context);
    return Scaffold(
      body: AsyncView<Receipt>(
        value: async,
        onRetry: () => ref.invalidate(receiptProvider(contributionId)),
        loading: Padding(
          padding: EdgeInsets.fromLTRB(16, pad.top + 16, 16, 0),
          child: const Column(
            children: [
              SkeletonBox(height: 44, radius: 22),
              SizedBox(height: 28),
              SkeletonBox(height: 90, width: 200),
              SizedBox(height: 24),
              SkeletonBox(height: 420, radius: 22),
            ],
          ),
        ),
        data: (r) => Column(
          children: [
            Expanded(
              child: ListView(
                padding: EdgeInsets.fromLTRB(16, pad.top + 16, 16, 16),
                children: [
                  _TopBar(onBack: () => context.canPop() ? context.pop() : context.go('/')),
                  const SizedBox(height: 26),
                  _AmountBlock(receipt: r),
                  const SizedBox(height: 24),
                  TicketCard(
                    rows: [
                      TicketRow(label: 'Daret', value: r.daretNom),
                      TicketRow(label: 'Tour', value: '${r.cycleNumero}', tabular: true),
                      TicketRow(label: 'Membre', value: r.membreNom),
                      TicketRow(label: 'Payé le', value: formatDateTime(r.datePaiement), tabular: true),
                      const TicketRow(label: 'Mode', value: 'Paiement simulé'),
                    ],
                    footerPadding: const EdgeInsets.fromLTRB(18, 10, 18, 20),
                    footer: _QrBlock(code: r.codeRecu),
                  ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(16, 8, 16, math.max(pad.bottom, 16) + 4),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ActionButton(
                    label: 'Exporter en PDF',
                    subtitle: 'Télécharger ou imprimer le reçu',
                    onPressed: () => _exportPdf(r),
                  ),
                  const SizedBox(height: 4),
                  LinkButton(
                    label: 'Copier le code du reçu',
                    fontSize: 14,
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: r.codeRecu));
                      showSnack(context, 'Code reçu copié : ${r.codeRecu}');
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  final VoidCallback onBack;
  const _TopBar({required this.onBack});

  @override
  Widget build(BuildContext context) => Row(
        children: [
          IconCircleButton(icon: Icons.chevron_left_rounded, iconSize: 24, tooltip: 'Retour', onPressed: onBack),
          const SizedBox(width: 10),
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                'Reçu de cotisation',
                style: context.text.titleLarge!.copyWith(fontSize: 21, letterSpacing: -0.21),
              ),
            ),
          ),
        ],
      );
}

class _AmountBlock extends StatelessWidget {
  final Receipt receipt;
  const _AmountBlock({required this.receipt});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      children: [
        Text('Montant versé', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: c.textMuted)),
        const SizedBox(height: 6),
        AmountText(receipt.montant, size: 52, letterSpacing: -2.1, currencySize: 18, currencyColor: c.textMuted),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            StatusPill.paiement('PAYE'),
            const SizedBox(width: 6),
            const StatusPill(label: 'Paiement simulé', tone: PillTone.neutral),
          ],
        ),
      ],
    );
  }
}

class _QrBlock extends StatelessWidget {
  final String code;
  const _QrBlock({required this.code});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          // Fond blanc conservé en sombre : nécessaire à la lecture du QR.
          decoration: BoxDecoration(
            color: c.onMajorelle,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: c.border),
          ),
          child: QrImageView(data: code, size: 164, padding: EdgeInsets.zero),
        ),
        const SizedBox(height: 14),
        SelectableText(
          code,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: AppFonts.display,
            fontFeatures: AppFonts.tabular,
            fontSize: 17,
            fontWeight: FontWeight.w800,
            letterSpacing: 1,
            color: c.textPrimary,
          ),
        ),
        const SizedBox(height: 4),
        Text('Scannez pour vérifier ce reçu', style: context.text.bodySmall),
      ],
    );
  }
}
