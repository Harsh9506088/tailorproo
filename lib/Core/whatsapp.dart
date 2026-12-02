import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../l10n/app_localizations.dart';

/// Opens WhatsApp on the shop's phone with a message ready to send to
/// [mobile]. The tailor presses send: nothing goes without them.
Future<void> openWhatsApp(BuildContext context, String mobile, String message) async {
  final digits = mobile.replaceAll(RegExp(r'\D'), '');
  final phone = digits.length == 10 ? '91$digits' : digits;
  final uri = Uri.parse('https://wa.me/$phone?text=${Uri.encodeComponent(message)}');
  final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
  if (!opened && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context)!.wizWhatsappMissing)),
    );
  }
}

/// Opens the phone's dialer with [mobile] filled in.
Future<void> callNumber(String mobile) async {
  await launchUrl(Uri(scheme: 'tel', path: mobile.replaceAll(RegExp(r'[^\d+]'), '')));
}
