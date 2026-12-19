import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/api_error.dart';
import '../../core/format.dart';
import '../../core/theme.dart';
import '../../shared/amount_text.dart';
import '../../shared/app_card.dart';
import '../../shared/form_fields.dart';
import '../../shared/icon_circle_button.dart';
import '../../shared/screen_header.dart';
import '../../shared/status.dart';
import '../../shared/widgets.dart';
import 'darets_repository.dart';
import 'models.dart';

/// Historique des cotisations avec filtres et pagination (F-23, F-24).
class ContributionsScreen extends ConsumerStatefulWidget {
  const ContributionsScreen({super.key});

  @override
  ConsumerState<ContributionsScreen> createState() => _ContributionsScreenState();
}

class _ContributionsScreenState extends ConsumerState<ContributionsScreen> {
  List<ContributionItem> _items = [];
  int _page = 0;
  int _totalPages = 1;
  bool _loading = false;
  String? _error;
  int _filterIdx = 0;

  static const _codes = [null, 'PAYE', 'EN_ATTENTE', 'EN_RETARD'];
  static const _labels = ['Toutes', 'Payées', 'À payer', 'En retard'];

  @override
  void initState() {
    super.initState();
    _load(page: 0);
  }

  Future<void> _load({int? page}) async {
    final target = page ?? _page;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final p = await ref.read(repoProvider).myContributions(statut: _codes[_filterIdx], page: target, size: 8);
      if (!mounted) return;
      setState(() {
        _items = p.items;
        _page = p.page;
        _totalPages = p.totalPages;
      });
    } catch (e) {
      if (mounted) setState(() => _error = errorMessage(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top + 16;
    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () => _load(page: 0),
        child: ListView(
          padding: EdgeInsets.only(top: top, bottom: 24),
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: ScreenHeader(
                title: 'Mes cotisations',
                actions: [
                  IconCircleButton(
                    icon: Icons.qr_code_scanner_rounded,
                    tooltip: 'Vérifier un reçu',
                    onPressed: () => context.push('/receipt/verify'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            FilterPillBar(
              labels: _labels,
              selected: _filterIdx,
              onSelected: (i) {
                setState(() => _filterIdx = i);
                _load(page: 0);
              },
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: _loading
                  ? const Column(
                      children: [
                        SkeletonBox(height: 68, radius: 20),
                        SizedBox(height: 8),
                        SkeletonBox(height: 68, radius: 20),
                        SizedBox(height: 8),
                        SkeletonBox(height: 68, radius: 20),
                      ],
                    )
                  : _error != null
                      ? ErrorView(message: _error!, onRetry: () => _load(page: _page))
                      : _items.isEmpty
                          ? EmptyState(
                              icon: Icons.receipt_long_outlined,
                              title: 'Aucune cotisation',
                              message: _filterIdx == 0
                                  ? 'Vos versements apparaîtront ici avec leur reçu.'
                                  : 'Aucune cotisation dans cette catégorie.',
                            )
                          : Column(
                              children: [
                                for (final (i, c) in _items.indexed) ...[
                                  if (i > 0) const SizedBox(height: 8),
                                  ContributionRow(item: c),
                                ],
                                PaginationBar(page: _page, totalPages: _totalPages, onPage: (p) => _load(page: p)),
                              ],
                            ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Ligne de cotisation : icône de statut, daret et tour, date ou reçu, montant.
/// Une cotisation payée ouvre son reçu.
class ContributionRow extends StatelessWidget {
  final ContributionItem item;
  const ContributionRow({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final paid = item.statut == 'PAYE';
    final late = item.statut == 'EN_RETARD';
    final (icon, tone) = paid
        ? (Icons.check_rounded, PillTone.success)
        : late
            ? (Icons.priority_high_rounded, PillTone.danger)
            : (Icons.event_outlined, PillTone.saffron);
    final detail = paid
        ? 'Payé le ${formatDayMonth(item.datePaiement ?? item.dateEcheance)}${item.codeRecu != null ? ' · ${item.codeRecu}' : ''}'
        : 'Échéance ${formatDayMonth(item.dateEcheance)}';

    return AppCard(
      padding: const EdgeInsets.fromLTRB(14, 12, 16, 12),
      onTap: paid ? () => context.push('/receipt/${item.id}') : null,
      child: Row(
        children: [
          ToneIcon(icon, tone: tone),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${item.daretNom} · tour ${item.cycleNumero}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.titleSmall,
                ),
                const SizedBox(height: 2),
                Text(detail, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.text.bodySmall),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              AmountText(item.montant, size: 15),
              const SizedBox(height: 3),
              StatusPill.paiement(item.statut),
            ],
          ),
        ],
      ),
    );
  }
}
