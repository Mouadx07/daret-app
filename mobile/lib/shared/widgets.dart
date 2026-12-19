import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/api_error.dart';
import '../core/format.dart';
import '../core/theme.dart';
import 'amount_text.dart';
import 'buttons.dart';
import 'zellige_motif.dart';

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

/// État vide : icône dans un cercle doux, titre et légende, dans une carte.
class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? message;
  final Widget? action;
  const EmptyState({super.key, required this.icon, required this.title, this.message, this.action});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 22, 18, 22),
      decoration: BoxDecoration(color: c.surface, borderRadius: BorderRadius.circular(20)),
      child: Column(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(color: c.primarySoft, shape: BoxShape.circle),
            child: Icon(icon, color: c.accentText, size: 22),
          ),
          const SizedBox(height: 12),
          Text(title, textAlign: TextAlign.center, style: context.text.titleMedium),
          if (message != null) ...[
            const SizedBox(height: 4),
            Text(message!, textAlign: TextAlign.center, style: context.text.bodySmall),
          ],
          if (action != null) ...[const SizedBox(height: 10), action!],
        ],
      ),
    );
  }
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

  @override
  Widget build(BuildContext context) => CircleAvatar(
        radius: radius,
        backgroundColor: backgroundColor ?? context.colors.primarySoft,
        child: Text(
          initialsOf(name),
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

/// Fenêtre "C'est votre tour" : carte majorelle, étoile zellige safran, cagnotte du tour.
/// `isCurrent: false` quand le tour n'a pas encore commencé (il approche).
Future<void> showYourTurnDialog(
  BuildContext context, {
  required String firstName,
  required String daretName,
  required int cycleNumero,
  required double cagnotte,
  required int membersCount,
  required int paidCount,
  required VoidCallback onViewDetail,
  bool isCurrent = true,
}) {
  return showDialog(
    context: context,
    builder: (dialogContext) {
      final c = dialogContext.colors;
      final soft = c.onMajorelle.withValues(alpha: 0.86);
      return Dialog(
        backgroundColor: c.onMajorelle.withValues(alpha: 0),
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: HeroCard(
          padding: const EdgeInsets.fromLTRB(22, 28, 22, 14),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ZelligeStar(size: 56, holeColor: c.majorelle),
              const SizedBox(height: 16),
              Semantics(
                header: true,
                child: Text(
                  isCurrent ? "C'est votre tour" : 'Votre tour approche',
                  style: dialogContext.text.headlineSmall!.copyWith(color: c.onMajorelle),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                isCurrent
                    ? '$firstName, vous recevez la cagnotte du tour $cycleNumero de « $daretName ».'
                    : '$firstName, la cagnotte du tour $cycleNumero de « $daretName » vous sera versée.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, height: 1.4, color: soft),
              ),
              const SizedBox(height: 18),
              AmountText.hero(cagnotte, color: c.onMajorelle, currencyColor: soft),
              const SizedBox(height: 8),
              Text(
                '$paidCount sur $membersCount ont déjà versé leur part',
                style: TextStyle(
                    fontSize: 12.5, fontWeight: FontWeight.w500, color: c.onMajorelle.withValues(alpha: 0.78)),
              ),
              const SizedBox(height: 22),
              OnMajorelleButton(
                label: 'Voir le détail du tour',
                onPressed: () {
                  Navigator.of(dialogContext).pop();
                  onViewDetail();
                },
              ),
              const SizedBox(height: 6),
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                style: TextButton.styleFrom(
                  foregroundColor: c.onMajorelle,
                  textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, fontFamily: AppFonts.body),
                ),
                child: const Text('Plus tard'),
              ),
            ],
          ),
        ),
      );
    },
  );
}
