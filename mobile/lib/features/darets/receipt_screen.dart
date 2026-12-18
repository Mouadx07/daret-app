import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import '../../shared/status.dart';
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
    return Scaffold(
      appBar: AppBar(title: const Text('Reçu de cotisation')),
      body: AsyncView<Receipt>(
        value: async,
        onRetry: () => ref.invalidate(receiptProvider(contributionId)),
        data: (r) => ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Column(
              children: [
                Text('Montant versé', style: TextStyle(fontSize: 13, color: context.colors.textMuted)),
                const SizedBox(height: 4),
                Text(
                  formatMad(r.montant),
                  style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                const StatusPill(label: 'Paiement simulé', tone: PillTone.saffron),
              ],
            ),
            const SizedBox(height: 18),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    StatusPill.paiement('PAYE'),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(8),
                      // Fond blanc conservé en sombre : nécessaire à la lecture du QR.
                      decoration: BoxDecoration(
                        color: context.colors.onMajorelle,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: QrImageView(data: r.codeRecu, size: 185),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Scannez pour vérifier ce reçu',
                      style: TextStyle(fontSize: 12, color: context.colors.textMuted),
                    ),
                    Divider(height: 28, color: context.colors.border),
                    Row(
                      children: [
                        Text('Reçu', style: TextStyle(fontSize: 12, color: context.colors.textMuted)),
                        const Spacer(),
                        Text(r.codeRecu, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Tour ${r.cycleNumero} · ${r.daretNom}',
                            style: TextStyle(fontSize: 12, color: context.colors.textMuted),
                          ),
                        ),
                        Text(
                          formatDateTime(r.datePaiement),
                          style: TextStyle(fontSize: 12, color: context.colors.textMuted),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            FilledButton.icon(
              onPressed: () => _exportPdf(r),
              icon: const Icon(Icons.picture_as_pdf_outlined, size: 18),
              label: const Text('Télécharger / Imprimer le PDF'),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () {
                Clipboard.setData(ClipboardData(text: r.codeRecu));
                showSnack(context, 'Code reçu copié : ${r.codeRecu}');
              },
              icon: const Icon(Icons.copy, size: 18),
              label: const Text('Copier le code reçu'),
            ),
          ],
        ),
      ),
    );
  }
}
