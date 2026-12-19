import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/api_error.dart';
import '../../core/format.dart';
import '../../core/theme.dart';
import '../../shared/form_fields.dart';
import '../../shared/icon_circle_button.dart';
import '../../shared/screen_header.dart';
import '../../shared/widgets.dart';
import '../home/home_screen.dart';
import 'darets_repository.dart';
import 'models.dart';

/// Liste des darets avec recherche, filtres et pagination (F-09).
class DaretsListScreen extends ConsumerStatefulWidget {
  const DaretsListScreen({super.key});

  @override
  ConsumerState<DaretsListScreen> createState() => _DaretsListScreenState();
}

class _DaretsListScreenState extends ConsumerState<DaretsListScreen> {
  final _search = TextEditingController();
  List<Daret> _items = [];
  int _page = 0;
  int _totalPages = 1;
  bool _loading = false;
  String? _error;

  String _q = '';
  int _statusIdx = 0;
  String? _periodicite;

  static const _statusCodes = [null, 'EN_COURS', 'OUVERTE', 'TERMINEE'];
  static const _statusLabels = ['Toutes', 'En cours', 'Ouvertes', 'Terminées'];
  static const _periodCodes = [null, 'MENSUELLE', 'QUINZAINE', 'HEBDOMADAIRE'];

  @override
  void initState() {
    super.initState();
    _search.addListener(() => setState(() {}));
    _load(page: 0);
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _load({int? page}) async {
    final target = page ?? _page;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final p = await ref.read(repoProvider).listDarets(
            q: _q,
            statut: _statusCodes[_statusIdx],
            periodicite: _periodicite,
            page: target,
            size: 6,
          );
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

  Future<void> _pickPeriod() async {
    final picked = await showModalBottomSheet<String>(
      context: context,
      builder: (sheet) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
                child: Text('Périodicité', style: sheet.text.titleLarge),
              ),
              for (final code in _periodCodes)
                _PeriodOption(
                  label: code == null ? 'Toutes' : periodiciteLabel(code),
                  selected: code == _periodicite,
                  // Chaîne vide : « Toutes » (null signifie « fermée sans choix »).
                  onTap: () => Navigator.of(sheet).pop(code ?? ''),
                ),
            ],
          ),
        ),
      ),
    );
    if (picked == null) return;
    setState(() => _periodicite = picked.isEmpty ? null : picked);
    _load(page: 0);
  }

  void _submitSearch(String v) {
    _q = v.trim();
    _load(page: 0);
  }

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top + 16;
    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () => _load(page: _page),
        child: ListView(
          padding: EdgeInsets.only(top: top, bottom: 24),
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: ScreenHeader(
                title: 'Mes darets',
                actions: [
                  IconCircleButton(
                    icon: Icons.add_rounded,
                    tooltip: 'Créer une daret',
                    onPressed: () async {
                      await context.push('/darets/new');
                      if (mounted) _load(page: 0);
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                controller: _search,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: 'Rechercher une daret',
                  prefixIcon: const Icon(Icons.search_rounded, size: 20),
                  suffixIcon: _search.text.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Effacer',
                          icon: const Icon(Icons.close_rounded, size: 20),
                          onPressed: () {
                            _search.clear();
                            _submitSearch('');
                          },
                        ),
                ),
                onSubmitted: _submitSearch,
              ),
            ),
            const SizedBox(height: 12),
            FilterPillBar(
              labels: _statusLabels,
              selected: _statusIdx,
              onSelected: (i) {
                setState(() => _statusIdx = i);
                _load(page: 0);
              },
              trailing: [
                FilterPill(
                  label: _periodicite == null ? 'Périodicité' : periodiciteLabel(_periodicite!),
                  selected: _periodicite != null,
                  trailingIcon: Icons.expand_more_rounded,
                  onTap: _pickPeriod,
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 10),
              child: Text(
                _loading ? 'Chargement…' : '${_items.length} résultat${_items.length > 1 ? 's' : ''} sur cette page',
                style: context.text.bodySmall,
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: _loading
                  ? const Column(
                      children: [
                        SkeletonBox(height: 72, radius: 20),
                        SizedBox(height: 10),
                        SkeletonBox(height: 72, radius: 20),
                        SizedBox(height: 10),
                        SkeletonBox(height: 72, radius: 20),
                      ],
                    )
                  : _error != null
                      ? ErrorView(message: _error!, onRetry: () => _load(page: _page))
                      : _items.isEmpty
                          ? const EmptyState(
                              icon: Icons.search_off_rounded,
                              title: 'Aucune daret trouvée',
                              message: 'Essayez un autre nom ou retirez un filtre.',
                            )
                          : Column(
                              children: [
                                for (final (i, d) in _items.indexed) ...[
                                  if (i > 0) const SizedBox(height: 10),
                                  DaretRow(
                                    daret: d,
                                    onTap: () async {
                                      await context.push('/darets/${d.id}');
                                      if (mounted) _load(page: _page);
                                    },
                                  ),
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

class _PeriodOption extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _PeriodOption({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      selected: selected,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 14),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                      fontSize: 14, fontWeight: selected ? FontWeight.w800 : FontWeight.w600, color: c.textPrimary),
                ),
              ),
              if (selected) Icon(Icons.check_rounded, size: 20, color: c.accentText),
            ],
          ),
        ),
      ),
    );
  }
}
