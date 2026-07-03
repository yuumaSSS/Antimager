import 'package:flutter/widgets.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/glass.dart';
import '../domain/entities/plan_location.dart';

/// Hands a plan [location] off to the user's maps app via the universal Google
/// Maps URL (opens the Google Maps app when installed, the browser otherwise).
/// Shows an error snackbar when nothing can handle it.
Future<void> openInGoogleMaps(
  BuildContext context,
  PlanLocation location,
) async {
  final uri = Uri.https('www.google.com', '/maps/search/', {
    'api': '1',
    'query': '${location.latitude},${location.longitude}',
  });

  var ok = false;
  try {
    ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
  } on Exception {
    ok = false;
  }
  if (!ok && context.mounted) {
    showGlassSnackBar(
      context,
      AppLocalizations.of(context).planLocationOpenFailed,
      kind: GlassSnackKind.error,
    );
  }
}

/// Opens a plan entry's [link] in the external browser/app. Bare links get an
/// https scheme so "meet.google.com/xyz" works as typed. Shows an error
/// snackbar when nothing can handle it.
Future<void> openPlanLink(BuildContext context, String link) async {
  final trimmed = link.trim();
  final uri = Uri.tryParse(
    trimmed.contains('://') ? trimmed : 'https://$trimmed',
  );

  var ok = false;
  if (uri != null) {
    try {
      ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } on Exception {
      ok = false;
    }
  }
  if (!ok && context.mounted) {
    showGlassSnackBar(
      context,
      AppLocalizations.of(context).planLinkOpenFailed,
      kind: GlassSnackKind.error,
    );
  }
}
