import 'package:flutter/widgets.dart';

/// Traduction légère FR / AR (RTL) pilotée par la locale de l'application.
String tr(BuildContext context, String fr, String ar) =>
    Localizations.localeOf(context).languageCode == 'ar' ? ar : fr;
