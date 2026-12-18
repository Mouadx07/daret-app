import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/api_error.dart';
import '../../core/format.dart';
import '../../core/theme.dart';
import '../../shared/widgets.dart';
import 'darets_repository.dart';
import 'models.dart';

/// Écran 16 : Historique des cotisations avec filtres et pagination (F-23, F-24).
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
  static const _labels = ['Tous', 'Payé', 'Attente', 'Retard'];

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
    return Scaffold(
      appBar: AppBar(title: const Text('Mes cotisations')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (var i = 0; i < _labels.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: InkWell(
                        onTap: () {
                          setState(() => _filterIdx = i);
                          _load(page: 0);
                        },
                        borderRadius: BorderRadius.circular(20),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                          decoration: BoxDecoration(
                            color: _filterIdx == i ? context.colors.majorelle : context.colors.surface,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: _filterIdx == i ? context.colors.majorelle : context.colors.border),
                          ),
                          child: Text(
                            _labels[i],
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: _filterIdx == i ? context.colors.onMajorelle : context.colors.textPrimary,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          Expanded(
            child: _loading
                ? ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    children: const [
                      SkeletonBox(height: 78),
                      SizedBox(height: 10),
                      SkeletonBox(height: 78),
                    ],
                  )
                : _error != null
                    ? ErrorView(message: _error!, onRetry: () => _load(page: _page))
                    : _items.isEmpty
                        ? Center(
                            child: Text('Aucune cotisation pour le moment.', style: TextStyle(color: context.colors.textMuted)),
                          )
                        : RefreshIndicator(
                            onRefresh: () => _load(page: 0),
                            child: ListView(
                              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                              children: [
                                for (final c in _items) _ContributionRow(item: c),
                                PaginationBar(
                                  page: _page,
                                  totalPages: _totalPages,
                                  onPage: (p) => _load(page: p),
                                ),
                              ],
                            ),
                          ),
          ),
        ],
      ),
    );
  }
}

class _ContributionRow extends StatelessWidget {
  final ContributionItem item;
  const _ContributionRow({required this.item});

  @override
  Widget build(BuildContext context) {
    final isPaid = item.statut == 'PAYE';
    final isLate = item.statut == 'EN_RETARD';
    final iconBg = isPaid ? context.colors.successSoft : (isLate ? context.colors.dangerSoft : context.colors.saffronSoft);
    final iconFg = isPaid ? context.colors.success : (isLate ? context.colors.danger : context.colors.saffronSoftText);
    final icon = isPaid
        ? Icons.check
        : isLate
            ? Icons.notifications_active_outlined
            : Icons.calendar_today_outlined;

    return Card(
      child: ListTile(
        leading: Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(color: iconBg, borderRadius: BorderRadius.circular(10)),
          child: Icon(icon, color: iconFg, size: 18),
        ),
        title: Text('${item.daretNom} · tour ${item.cycleNumero}',
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
        subtitle: Text(
          '${isPaid ? formatDate(item.datePaiement ?? item.dateEcheance) : 'Échéance ${formatDate(item.dateEcheance)}'} · ${formatMad(item.montant)}',
          style: TextStyle(fontSize: 12, color: context.colors.textMuted),
        ),
        trailing: StatusChip(
          label: isPaid ? 'Payé' : (isLate ? 'Retard' : 'Attente'),
          color: statusColor(context, item.statut),
        ),
        onTap: isPaid ? () => context.push('/receipt/${item.id}') : null,
      ),
    );
  }
}
