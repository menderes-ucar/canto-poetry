import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

String formatDate(BuildContext context, DateTime d) {
  final locale = Localizations.localeOf(context).toString();
  final now = DateTime.now();
  final f = d.year == now.year
      ? DateFormat.MMMd(locale).add_Hm()
      : DateFormat.yMMMd(locale);
  return f.format(d);
}
