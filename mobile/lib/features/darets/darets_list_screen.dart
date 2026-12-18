import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/api_error.dart';
import '../../core/format.dart';
import '../../core/theme.dart';
import '../../shared/widgets.dart';
import 'darets_repository.dart';
import 'models.dart';

/// Écran 14 : Liste des darets avec recherche, filtres et pagination (F-09).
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

  @override
  void initState() {
    super.initState();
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes darets'),
        actions: [
          IconButton(
            tooltip: 'Créer une daret',
            icon: const Icon(Icons.add),
            onPressed: () async {
              await context.push('/darets/new');
              if (mounted) _load(page: 0);
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: _search,
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: 'Rechercher une daret',
                    prefixIcon: Icon(Icons.search, color: context.colors.textMuted),
                    suffixIcon: _q.isEmpty
                        ? null
                        : IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _search.clear();
                              _q = '';
                              _load(page: 0);
                            },
                          ),
                  ),
                  onSubmitted: (v) {
                    _q = v;
                    _load(page: 0);
                  },
                ),
                const SizedBox(height: 12),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (var i = 0; i < _statusLabels.length; i++)
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: InkWell(
                            onTap: () {
                              setState(() => _statusIdx = i);
                              _load(page: 0);
                            },
                            borderRadius: BorderRadius.circular(20),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                              decoration: BoxDecoration(
                                color: _statusIdx == i ? context.colors.majorelle : context.colors.surface,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: _statusIdx == i ? context.colors.majorelle : context.colors.border),
                              ),
                              child: Text(
                                _statusLabels[i],
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: _statusIdx == i ? context.colors.onMajorelle : context.colors.textPrimary,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    PopupMenuButton<String?>(
                      initialValue: _periodicite,
                      onSelected: (v) {
                        setState(() => _periodicite = v);
                        _load(page: 0);
                      },
                      itemBuilder: (_) => const [
                        PopupMenuItem(value: null, child: Text('Toutes')),
                        PopupMenuItem(value: 'MENSUELLE', child: Text('Mensuelle')),
                        PopupMenuItem(value: 'HEBDOMADAIRE', child: Text('Hebdomadaire')),
                        PopupMenuItem(value: 'QUINZAINE', child: Text('Quinzaine')),
                      ],
                      child: Row(
                        children: [
                          Text(
                            'Périodicité : ${_periodicite == null ? 'Toutes' : periodiciteLabel(_periodicite!)}',
                            style: TextStyle(fontSize: 12, color: context.colors.textMuted, fontWeight: FontWeight.w600),
                          ),
                          Icon(Icons.arrow_drop_down, size: 18, color: context.colors.textMuted),
                        ],
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '${_items.length} résultat${_items.length > 1 ? 's' : ''}',
                      style: TextStyle(fontSize: 12, color: context.colors.textMuted),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: _loading
                ? ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    children: const [
                      SkeletonBox(height: 76),
                      SizedBox(height: 10),
                      SkeletonBox(height: 76),
                      SizedBox(height: 10),
                      SkeletonBox(height: 76),
                    ],
                  )
                : _error != null
                    ? ErrorView(message: _error!, onRetry: () => _load(page: _page))
                    : _items.isEmpty
                        ? Center(
                            child: Text('Aucune daret trouvée.', style: TextStyle(color: context.colors.textMuted)),
                          )
                        : ListView(
                            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                            children: [
                              for (final d in _items)
                                Card(
                                  child: ListTile(
                                    title: Text(d.nom, style: const TextStyle(fontWeight: FontWeight.w700)),
                                    subtitle: Text(
                                      '${periodiciteLabel(d.periodicite)} · ${formatMad(d.montant)}',
                                      style: TextStyle(fontSize: 12, color: context.colors.textMuted),
                                    ),
                                    trailing: StatusChip(
                                      label: daretStatutLabel(d.statut),
                                      color: statusColor(context, d.statut),
                                    ),
                                    onTap: () async {
                                      await context.push('/darets/${d.id}');
                                      if (mounted) _load(page: _page);
                                    },
                                  ),
                                ),
                              PaginationBar(
                                page: _page,
                                totalPages: _totalPages,
                                onPage: (p) => _load(page: p),
                              ),
                            ],
                          ),
          ),
        ],
      ),
    );
  }
}
