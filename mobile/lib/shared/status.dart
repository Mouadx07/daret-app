import 'package:flutter/material.dart';

import '../core/theme.dart';

/// Famille de statut : un même code (EN_ATTENTE, EN_COURS) n'a pas le même
/// libellé selon l'objet qu'il décrit.
enum StatusDomain { daret, cycle, paiement, membre }

/// Ton visuel d'une pastille : chaque ton correspond à une paire fond doux / texte.
enum PillTone { primary, saffron, success, danger, neutral }

/// Codes connus par famille, tels que renvoyés par l'API.
const statusCodes = <StatusDomain, List<String>>{
  StatusDomain.daret: ['OUVERTE', 'EN_COURS', 'TERMINEE', 'ANNULEE'],
  StatusDomain.cycle: ['A_VENIR', 'EN_COURS', 'CLOTURE'],
  StatusDomain.paiement: ['EN_ATTENTE', 'PAYE', 'EN_RETARD'],
  StatusDomain.membre: ['EN_ATTENTE', 'ACTIF', 'SUSPENDU', 'QUITTE'],
};

/// Libellé et ton d'un statut.
typedef StatusInfo = ({String label, PillTone tone});

/// Correspondance unique statut → libellé français et ton.
StatusInfo statusInfo(StatusDomain domain, String code) => switch ((domain, code)) {
      (StatusDomain.daret, 'OUVERTE') => (label: 'Ouverte', tone: PillTone.saffron),
      (StatusDomain.daret, 'EN_COURS') => (label: 'En cours', tone: PillTone.primary),
      (StatusDomain.daret, 'TERMINEE') => (label: 'Terminée', tone: PillTone.success),
      (StatusDomain.daret, 'ANNULEE') => (label: 'Annulée', tone: PillTone.neutral),
      (StatusDomain.cycle, 'A_VENIR') => (label: 'À venir', tone: PillTone.neutral),
      (StatusDomain.cycle, 'EN_COURS') => (label: 'En cours', tone: PillTone.primary),
      (StatusDomain.cycle, 'CLOTURE') => (label: 'Clôturé', tone: PillTone.success),
      (StatusDomain.paiement, 'EN_ATTENTE') => (label: 'À payer', tone: PillTone.saffron),
      (StatusDomain.paiement, 'PAYE') => (label: 'Payé', tone: PillTone.success),
      (StatusDomain.paiement, 'EN_RETARD') => (label: 'En retard', tone: PillTone.danger),
      (StatusDomain.membre, 'EN_ATTENTE') => (label: 'En attente', tone: PillTone.saffron),
      (StatusDomain.membre, 'ACTIF') => (label: 'Actif', tone: PillTone.success),
      (StatusDomain.membre, 'SUSPENDU') => (label: 'Suspendu', tone: PillTone.danger),
      (StatusDomain.membre, 'QUITTE') => (label: 'Parti', tone: PillTone.neutral),
      _ => (label: code, tone: PillTone.neutral),
    };

/// Couleurs (fond, texte) d'un ton.
(Color, Color) toneColors(AppColors c, PillTone tone) => switch (tone) {
      PillTone.primary => (c.primarySoft, c.primarySoftText),
      PillTone.saffron => (c.saffronSoft, c.saffronSoftText),
      PillTone.success => (c.successSoft, c.success),
      PillTone.danger => (c.dangerSoft, c.danger),
      PillTone.neutral => (c.track, c.textMuted),
    };

/// Pastille de statut arrondie. `filled: false` n'affiche que le texte coloré.
class StatusPill extends StatelessWidget {
  final String label;
  final PillTone tone;
  final bool filled;
  const StatusPill({super.key, required this.label, this.tone = PillTone.neutral, this.filled = true});

  factory StatusPill.of(StatusDomain domain, String code, {Key? key, bool filled = true}) {
    final info = statusInfo(domain, code);
    return StatusPill(key: key, label: info.label, tone: info.tone, filled: filled);
  }

  factory StatusPill.daret(String code, {Key? key, bool filled = true}) =>
      StatusPill.of(StatusDomain.daret, code, key: key, filled: filled);

  factory StatusPill.cycle(String code, {Key? key, bool filled = true}) =>
      StatusPill.of(StatusDomain.cycle, code, key: key, filled: filled);

  factory StatusPill.paiement(String code, {Key? key, bool filled = true}) =>
      StatusPill.of(StatusDomain.paiement, code, key: key, filled: filled);

  factory StatusPill.membre(String code, {Key? key, bool filled = true}) =>
      StatusPill.of(StatusDomain.membre, code, key: key, filled: filled);

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = toneColors(context.colors, tone);
    final text = Text(
      label,
      maxLines: 1,
      style: TextStyle(color: fg, fontSize: 11.5, fontWeight: FontWeight.w700, height: 1.2, letterSpacing: 0),
    );
    if (!filled) return text;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(999)),
      child: text,
    );
  }
}

/// Icône dans un cercle doux, colorée selon un ton (lignes de liste, notifications).
class ToneIcon extends StatelessWidget {
  final IconData icon;
  final PillTone tone;
  final double size;
  const ToneIcon(this.icon, {super.key, this.tone = PillTone.primary, this.size = 40});

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = toneColors(context.colors, tone);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
      child: Icon(icon, size: size * 0.5, color: fg),
    );
  }
}
