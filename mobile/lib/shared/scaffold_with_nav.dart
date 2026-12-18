import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/theme.dart';
import '../features/darets/darets_repository.dart';
import 'icon_circle_button.dart';

class ScaffoldWithNav extends ConsumerWidget {
  final String location;
  final Widget child;
  const ScaffoldWithNav({super.key, required this.location, required this.child});

  static const _paths = ['/', '/dashboard', '/notifications', '/profile'];

  int get _index {
    if (location.startsWith('/dashboard')) return 1;
    if (location.startsWith('/notifications')) return 2;
    if (location.startsWith('/profile')) return 3;
    return 0;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unread = ref.watch(notificationsProvider).valueOrNull?.where((n) => !n.lue).length ?? 0;

    return Scaffold(
      body: child,
      bottomNavigationBar: AppNavBar(
        selectedIndex: _index,
        onSelected: (i) => context.go(_paths[i]),
        unreadCount: unread,
      ),
    );
  }
}

/// Barre de navigation principale : surface, filet supérieur, onglet actif en `accentText`,
/// point safran sur les alertes non lues.
class AppNavBar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final int unreadCount;

  const AppNavBar({super.key, required this.selectedIndex, required this.onSelected, this.unreadCount = 0});

  static const _items = [
    (icon: Icons.home_outlined, label: 'Accueil'),
    (icon: Icons.bar_chart_rounded, label: 'Tableau'),
    (icon: Icons.notifications_none_rounded, label: 'Alertes'),
    (icon: Icons.person_outline_rounded, label: 'Profil'),
  ];

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final bottom = math.max(MediaQuery.viewPaddingOf(context).bottom, 24.0);
    return Container(
      decoration: BoxDecoration(
        color: c.surface,
        border: Border(top: BorderSide(color: c.divider)),
      ),
      padding: EdgeInsets.fromLTRB(8, 8, 8, bottom),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          for (var i = 0; i < _items.length; i++)
            _NavItem(
              icon: _items[i].icon,
              label: _items[i].label,
              selected: i == selectedIndex,
              badge: i == 2 && unreadCount > 0,
              semanticExtra: i == 2 && unreadCount > 0 ? '$unreadCount non lues' : null,
              onTap: () => onSelected(i),
            ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final bool badge;
  final String? semanticExtra;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.badge,
    required this.onTap,
    this.semanticExtra,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final color = selected ? c.accentText : c.textMuted;
    return Semantics(
      button: true,
      selected: selected,
      label: semanticExtra == null ? label : '$label, $semanticExtra',
      excludeSemantics: true,
      child: InkResponse(
        onTap: onTap,
        radius: 36,
        highlightShape: BoxShape.circle,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 64, minHeight: 48),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Icon(icon, size: 22, color: color),
                  if (badge)
                    Positioned(
                      top: -2,
                      right: -3,
                      child: UnreadDot(borderColor: c.surface),
                    ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  height: 1.2,
                  fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
