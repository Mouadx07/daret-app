import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../core/theme.dart';
import '../../shared/app_card.dart';
import '../../shared/buttons.dart';
import '../../shared/icon_circle_button.dart';
import '../../shared/pinned_layout.dart';
import '../../shared/screen_header.dart';
import '../../shared/status.dart';
import '../../shared/widgets.dart';
import '../home/home_screen.dart';
import 'darets_repository.dart';

/// Longueur d'un code d'invitation (généré par le serveur).
const inviteCodeLength = 8;

/// Garde les lettres et chiffres d'un texte saisi, collé ou scanné, en majuscules.
String normalizeInviteCode(String raw) => raw.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');

/// Code affiché en deux groupes : « ABCD EFGH ».
String formatInviteCode(String code) => code.length <= 4 ? code : '${code.substring(0, 4)}\u2009${code.substring(4)}';

class JoinDaretScreen extends ConsumerStatefulWidget {
  const JoinDaretScreen({super.key});

  @override
  ConsumerState<JoinDaretScreen> createState() => _JoinDaretScreenState();
}

class _JoinDaretScreenState extends ConsumerState<JoinDaretScreen> {
  final _code = TextEditingController();
  final _focus = FocusNode();
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _code.addListener(() => setState(() => _error = null));
    _focus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _code.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final code = _code.text;
    if (code.length != inviteCodeLength) {
      setState(() => _error = 'Le code contient $inviteCodeLength caractères');
      return;
    }
    setState(() => _loading = true);
    final ok = await runAction(
      context,
      () => ref.read(repoProvider).join(code),
      success: 'Demande envoyée. En attente de validation.',
    );
    if (mounted) setState(() => _loading = false);
    if (ok) {
      ref.invalidate(homeDaretsProvider);
      if (mounted) context.pop();
    }
  }

  Future<void> _scan() async {
    final scanned = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const _ScanSheet(),
    );
    if (scanned == null || !mounted) return;
    final code = normalizeInviteCode(scanned);
    _code.value = TextEditingValue(
      text: code.substring(0, code.length.clamp(0, inviteCodeLength)),
      selection: TextSelection.collapsed(offset: code.length.clamp(0, inviteCodeLength)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final complete = _code.text.length == inviteCodeLength;
    return Scaffold(
      body: PinnedBottomLayout(
        items: [
          ScreenHeader(
            title: 'Rejoindre une daret',
            actions: [
              IconCircleButton(icon: Icons.qr_code_scanner_rounded, tooltip: 'Scanner un QR code', onPressed: _scan),
            ],
          ),
          const SizedBox(height: 26),
          Text("Code d'invitation", style: context.text.titleLarge),
          const SizedBox(height: 4),
          Text(
            "Saisissez les $inviteCodeLength caractères reçus de l'organisateur, ou scannez son QR code.",
            style: context.text.bodySmall,
          ),
          const SizedBox(height: 18),
          _CodeInput(controller: _code, focusNode: _focus, onSubmitted: _submit, hasError: _error != null),
          if (_error != null) ...[
            const SizedBox(height: 8),
            Text(_error!, style: context.text.bodySmall!.copyWith(color: context.colors.danger)),
          ],
          const SizedBox(height: 26),
          AppCard.info(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                const ToneIcon(Icons.hourglass_empty_rounded, tone: PillTone.saffron),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    "L'organisateur doit accepter votre demande avant le démarrage de la daret.",
                    style: context.text.bodySmall!.copyWith(color: context.colors.textPrimary),
                  ),
                ),
              ],
            ),
          ),
        ],
        bottom: ActionButton(
          label: 'Envoyer ma demande',
          subtitle: complete ? 'Code ${formatInviteCode(_code.text)}' : 'Code à $inviteCodeLength caractères',
          loading: _loading,
          onPressed: complete ? _submit : null,
        ),
      ),
    );
  }
}

/// Saisie segmentée : un champ invisible pilote huit cases, en deux groupes de quatre.
class _CodeInput extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final VoidCallback onSubmitted;
  final bool hasError;

  const _CodeInput(
      {required this.controller, required this.focusNode, required this.onSubmitted, required this.hasError});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final text = controller.text;
    final focused = focusNode.hasFocus;

    Widget box(int i) {
      final active = focused && (i == text.length || (i == inviteCodeLength - 1 && text.length == inviteCodeLength));
      final borderColor = hasError
          ? c.danger
          : active
              ? c.accentText
              : c.border;
      return Expanded(
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          height: 58,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: borderColor, width: active || hasError ? 1.5 : 1),
          ),
          child: Text(
            i < text.length ? text[i] : '',
            style: TextStyle(
              fontFamily: AppFonts.display,
              fontFeatures: AppFonts.tabular,
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: c.textPrimary,
            ),
          ),
        ),
      );
    }

    return Semantics(
      label: "Code d'invitation",
      value: text,
      textField: true,
      child: Stack(
        children: [
          Row(
            children: [
              for (var i = 0; i < inviteCodeLength; i++) ...[
                if (i == 4)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Container(width: 8, height: 2, color: c.textFaint),
                  )
                else if (i > 0)
                  const SizedBox(width: 6),
                box(i),
              ],
            ],
          ),
          // Champ réel, transparent, au-dessus des cases : clavier, collage et effacement.
          Positioned.fill(
            child: TextField(
              controller: controller,
              focusNode: focusNode,
              autofocus: true,
              showCursor: false,
              enableInteractiveSelection: false,
              autocorrect: false,
              enableSuggestions: false,
              textCapitalization: TextCapitalization.characters,
              keyboardType: TextInputType.visiblePassword,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => onSubmitted(),
              inputFormatters: [
                TextInputFormatter.withFunction((oldValue, newValue) {
                  final t = normalizeInviteCode(newValue.text);
                  final cut = t.length > inviteCodeLength ? t.substring(0, inviteCodeLength) : t;
                  return TextEditingValue(text: cut, selection: TextSelection.collapsed(offset: cut.length));
                }),
              ],
              style: TextStyle(color: c.surface.withValues(alpha: 0), fontSize: 1),
              decoration: const InputDecoration(
                filled: false,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                counterText: '',
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Feuille de scan du QR code d'invitation.
class _ScanSheet extends StatefulWidget {
  const _ScanSheet();

  @override
  State<_ScanSheet> createState() => _ScanSheetState();
}

class _ScanSheetState extends State<_ScanSheet> {
  bool _done = false;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Scanner le QR code', style: context.text.titleLarge),
            const SizedBox(height: 4),
            Text("Visez le QR affiché par l'organisateur.", style: context.text.bodySmall),
            const SizedBox(height: 18),
            ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: SizedBox.square(
                dimension: 260,
                child: ColoredBox(
                  color: c.bg,
                  child: MobileScanner(
                    onDetect: (capture) {
                      final raw = capture.barcodes.firstOrNull?.rawValue;
                      if (_done || raw == null || normalizeInviteCode(raw).length < inviteCodeLength) return;
                      _done = true;
                      Navigator.of(context).pop(raw);
                    },
                    errorBuilder: (_, __) => Center(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Text(
                          'Caméra indisponible.\nSaisissez le code à la main.',
                          textAlign: TextAlign.center,
                          style: context.text.bodySmall,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            LinkButton(label: 'Saisir le code à la main', fontSize: 14, onPressed: () => Navigator.of(context).pop()),
          ],
        ),
      ),
    );
  }
}
