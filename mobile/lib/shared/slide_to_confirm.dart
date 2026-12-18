import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/theme.dart';

/// Glissière de confirmation du paiement : faire glisser le bouton blanc au-delà de 85 %
/// confirme ; relâché avant, il revient. Un appui long ou l'action d'accessibilité
/// déclenchent la même confirmation.
class SlideToConfirm extends StatefulWidget {
  final String label;

  /// Libellé lu par les lecteurs d'écran (ex. "Glisser pour payer 500 MAD").
  final String semanticLabel;

  /// Appelé une fois confirmé. Le bouton reste en bout de piste pendant l'attente,
  /// puis revient au départ si l'écran est toujours affiché.
  final Future<void> Function() onConfirmed;
  final bool enabled;

  const SlideToConfirm({
    super.key,
    required this.onConfirmed,
    required this.semanticLabel,
    this.label = 'Glisser pour payer',
    this.enabled = true,
  });

  static const double height = 68;
  static const double knobSize = 56;
  static const double inset = 6;
  static const double threshold = 0.85;

  @override
  State<SlideToConfirm> createState() => _SlideToConfirmState();
}

class _SlideToConfirmState extends State<SlideToConfirm> with SingleTickerProviderStateMixin {
  // Position du bouton, de 0 (départ) à 1 (bout de piste).
  late final AnimationController _pos = AnimationController(vsync: this, duration: const Duration(milliseconds: 320));
  bool _busy = false;

  @override
  void dispose() {
    _pos.dispose();
    super.dispose();
  }

  bool get _active => widget.enabled && !_busy;

  void _onDragUpdate(DragUpdateDetails d, double travel) {
    if (!_active || travel <= 0) return;
    _pos.value = (_pos.value + d.delta.dx / travel).clamp(0.0, 1.0);
  }

  void _onDragEnd(DragEndDetails _) {
    if (!_active) return;
    if (_pos.value >= SlideToConfirm.threshold) {
      _confirm();
    } else {
      _pos.animateTo(0, curve: Curves.easeOutBack);
    }
  }

  Future<void> _confirm() async {
    if (!_active) return;
    setState(() => _busy = true);
    HapticFeedback.mediumImpact();
    await _pos.animateTo(1, duration: const Duration(milliseconds: 160), curve: Curves.easeOut);
    try {
      await widget.onConfirmed();
    } finally {
      if (mounted) {
        setState(() => _busy = false);
        _pos.animateTo(0, curve: Curves.easeOutCubic);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      button: true,
      enabled: _active,
      label: widget.semanticLabel,
      hint: 'Appui long pour confirmer',
      excludeSemantics: true,
      onTap: _active ? _confirm : null,
      onLongPress: _active ? _confirm : null,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 150),
        opacity: widget.enabled ? 1 : 0.5,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final travel = width - SlideToConfirm.knobSize - 2 * SlideToConfirm.inset;
            return GestureDetector(
              onLongPress: _active ? _confirm : null,
              onHorizontalDragUpdate: (d) => _onDragUpdate(d, travel),
              onHorizontalDragEnd: _onDragEnd,
              child: Container(
                height: SlideToConfirm.height,
                decoration: BoxDecoration(
                  color: c.majorelle,
                  borderRadius: BorderRadius.circular(SlideToConfirm.height / 2),
                ),
                child: AnimatedBuilder(
                  animation: _pos,
                  builder: (context, _) {
                    final v = _pos.value.clamp(0.0, 1.0);
                    return Stack(
                      alignment: Alignment.center,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(left: 40),
                          child: Opacity(
                            opacity: (1 - v * 1.6).clamp(0.0, 1.0),
                            child: Text(
                              widget.label,
                              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: c.onMajorelle),
                            ),
                          ),
                        ),
                        Positioned(
                          right: 22,
                          child: Opacity(
                            opacity: (1 - v * 2).clamp(0.0, 1.0),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                for (final a in const [0.25, 0.5, 0.8])
                                  Padding(
                                    padding: const EdgeInsets.only(left: 2),
                                    child: Icon(
                                      Icons.chevron_right_rounded,
                                      size: 16,
                                      color: c.onMajorelle.withValues(alpha: a),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                        Positioned(
                          left: SlideToConfirm.inset + travel * v,
                          top: SlideToConfirm.inset,
                          child: Container(
                            width: SlideToConfirm.knobSize,
                            height: SlideToConfirm.knobSize,
                            decoration: BoxDecoration(color: c.onMajorelle, shape: BoxShape.circle),
                            alignment: Alignment.center,
                            child: _busy
                                ? SizedBox.square(
                                    dimension: 22,
                                    child: CircularProgressIndicator(strokeWidth: 2.4, color: c.majorelle),
                                  )
                                : Icon(Icons.keyboard_double_arrow_right_rounded, size: 24, color: c.majorelle),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
