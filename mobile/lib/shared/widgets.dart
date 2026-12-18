import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/api_error.dart';
import '../core/format.dart';
import '../core/theme.dart';
import 'zellige_header.dart';

void showSnack(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

Future<bool> runAction(BuildContext context, Future<void> Function() action, {String? success}) async {
  try {
    await action();
    if (context.mounted && success != null) showSnack(context, success);
    return true;
  } catch (e) {
    if (context.mounted) showSnack(context, errorMessage(e));
    return false;
  }
}

class ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const ErrorView({super.key, required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: context.colors.dangerSoft, shape: BoxShape.circle),
              child: Icon(Icons.cloud_off_rounded, size: 32, color: context.colors.danger),
            ),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center, style: TextStyle(color: context.colors.textPrimary)),
            const SizedBox(height: 14),
            OutlinedButton(onPressed: onRetry, child: const Text('Réessayer')),
          ]),
        ),
      );
}

class AsyncView<T> extends StatelessWidget {
  final AsyncValue<T> value;
  final Widget Function(T data) data;
  final VoidCallback onRetry;
  final Widget? loading;
  const AsyncView({
    super.key,
    required this.value,
    required this.data,
    required this.onRetry,
    this.loading,
  });

  @override
  Widget build(BuildContext context) => value.when(
        data: data,
        loading: () => loading ?? const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErrorView(message: errorMessage(e), onRetry: onRetry),
      );
}

class StatusChip extends StatelessWidget {
  final String label;
  final Color color;
  const StatusChip({super.key, required this.label, required this.color});

  /// Associe la couleur d'état à sa paire fond doux / texte de la palette.
  (Color, Color) _pair(AppColors c) {
    if (color == c.success) return (c.successSoft, c.success);
    if (color == c.saffron) return (c.saffronSoft, c.saffronSoftText);
    if (color == c.danger) return (c.dangerSoft, c.danger);
    if (color == c.accentText || color == c.majorelle) return (c.primarySoft, c.primarySoftText);
    if (color == c.textMuted) return (c.track, c.textMuted);
    return (color.withValues(alpha: 0.14), color);
  }

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = _pair(context.colors);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(999)),
      child: Text(label, style: TextStyle(color: fg, fontSize: 11.5, fontWeight: FontWeight.w700, letterSpacing: 0)),
    );
  }
}

Color statusColor(BuildContext context, String status) => switch (status) {
      'ACTIF' || 'PAYE' || 'CLOTURE' || 'TERMINEE' => context.colors.success,
      'EN_COURS' || 'NOUVEAU' => context.colors.accentText,
      'OUVERTE' || 'EN_ATTENTE' || 'A_VENIR' => context.colors.saffron,
      'EN_RETARD' || 'SUSPENDU' || 'ANNULEE' => context.colors.danger,
      _ => context.colors.textMuted,
    };

class SegmentedToggle extends StatelessWidget {
  final List<String> labels;
  final int index;
  final ValueChanged<int> onChanged;
  const SegmentedToggle({
    super.key,
    required this.labels,
    required this.index,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: context.colors.track.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        children: [
          for (var i = 0; i < labels.length; i++)
            Expanded(
              child: GestureDetector(
                onTap: () => onChanged(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: i == index ? context.colors.surface : Colors.transparent,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    labels[i],
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: i == index ? FontWeight.w700 : FontWeight.w500,
                      color: i == index ? context.colors.textPrimary : context.colors.textMuted,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class InitialsAvatar extends StatelessWidget {
  final String name;
  final double radius;
  final Color? backgroundColor;
  final Color? textColor;
  const InitialsAvatar({
    super.key,
    required this.name,
    this.radius = 22,
    this.backgroundColor,
    this.textColor,
  });

  String get _initials {
    final parts = name.trim().split(RegExp(r'\s+')).where((e) => e.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  @override
  Widget build(BuildContext context) => CircleAvatar(
        radius: radius,
        backgroundColor: backgroundColor ?? context.colors.primarySoft,
        child: Text(
          _initials,
          style: TextStyle(
            color: textColor ?? context.colors.accentText,
            fontWeight: FontWeight.w700,
            fontSize: radius * 0.65,
          ),
        ),
      );
}

class SkeletonBox extends StatefulWidget {
  final double height;
  final double? width;
  final double radius;
  const SkeletonBox({super.key, required this.height, this.width, this.radius = 12});

  @override
  State<SkeletonBox> createState() => _SkeletonBoxState();
}

class _SkeletonBoxState extends State<SkeletonBox> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200))..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final base = c.track;
    final highlight = Color.lerp(c.track, c.surface, 0.6)!;
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, __) {
        final v = _ctrl.value;
        return Container(
          height: widget.height,
          width: widget.width,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.radius),
            gradient: LinearGradient(
              begin: Alignment(-1.5 + v * 3, 0),
              end: Alignment(-0.5 + v * 3, 0),
              colors: [base, highlight, base],
            ),
          ),
        );
      },
    );
  }
}

class PaginationBar extends StatelessWidget {
  final int page;
  final int totalPages;
  final ValueChanged<int> onPage;
  const PaginationBar({super.key, required this.page, required this.totalPages, required this.onPage});

  @override
  Widget build(BuildContext context) {
    if (totalPages <= 1) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var i = 0; i < totalPages && i < 6; i++)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: InkWell(
                onTap: i == page ? null : () => onPage(i),
                borderRadius: BorderRadius.circular(17),
                child: Container(
                  width: 34,
                  height: 34,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: i == page ? context.colors.majorelle : context.colors.surface,
                    borderRadius: BorderRadius.circular(17),
                    border: Border.all(color: i == page ? context.colors.majorelle : context.colors.border),
                  ),
                  child: Text(
                    '${i + 1}',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: i == page ? context.colors.onMajorelle : context.colors.textPrimary,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Écran modal "C'est votre tour" (F-26, RG-12 : vocabulaire neutre).
Future<void> showYourTurnDialog(
  BuildContext context, {
  required String firstName,
  required String daretName,
  required int cycleNumero,
  required double cagnotte,
  required int membersCount,
  required int paidCount,
  required VoidCallback onViewDetail,
}) {
  return showDialog(
    context: context,
    builder: (c) => Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      clipBehavior: Clip.antiAlias,
      child: ZelligeHeader(
        padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 58,
              height: 58,
              decoration: BoxDecoration(
                color: context.colors.saffron,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(Icons.account_balance_wallet_outlined, color: context.colors.onSaffron, size: 30),
            ),
            const SizedBox(height: 16),
            Text(
              "C'est votre tour",
              style: context.text.headlineSmall!.copyWith(color: context.colors.onMajorelle),
            ),
            const SizedBox(height: 8),
            Text(
              '$firstName, vous recevez la cagnotte du tour $cycleNumero de $daretName.',
              textAlign: TextAlign.center,
              style: TextStyle(color: context.colors.onMajorelle.withValues(alpha: 0.9), fontSize: 13),
            ),
            const SizedBox(height: 16),
            Text(
              formatMad(cagnotte),
              style: context.text.headlineLarge!.copyWith(color: context.colors.onMajorelle),
            ),
            const SizedBox(height: 4),
            Text(
              'Versés par $membersCount membres · $paidCount déjà reçus',
              style: TextStyle(color: context.colors.onMajorelle.withValues(alpha: 0.8), fontSize: 12),
            ),
            const SizedBox(height: 24),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: context.colors.onMajorelle,
                foregroundColor: context.colors.majorelle,
              ),
              onPressed: () {
                Navigator.of(c).pop();
                onViewDetail();
              },
              child: const Text('Voir le détail du tour'),
            ),
            const SizedBox(height: 10),
            OutlinedButton(
              style: OutlinedButton.styleFrom(
                foregroundColor: context.colors.onMajorelle,
                backgroundColor: Colors.transparent,
                side: BorderSide(color: context.colors.onMajorelle.withValues(alpha: 0.35)),
              ),
              onPressed: () => Navigator.of(c).pop(),
              child: const Text('Fermer'),
            ),
          ],
        ),
      ),
    ),
  );
}
