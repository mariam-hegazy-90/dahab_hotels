import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

/// Opens a phone number, an email address or a website outside the app.
Future<void> openExternalLink(BuildContext context, String rawLink) async {
  var link = rawLink.trim();
  if (!link.contains(':')) {
    link = 'https://$link';
  }

  var opened = false;
  try {
    opened =
        await launchUrl(Uri.parse(link), mode: LaunchMode.externalApplication);
  } catch (_) {
    opened = false;
  }

  if (!opened && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Could not open this link')),
    );
  }
}
