import 'package:flutter/material.dart';

import '../../Core/Theme/tokens.dart';
import '../../l10n/app_localizations.dart';

/// One place for what an order's status is called, how it looks, and what
/// comes next: New → Stitching → Ready → Delivered.
class OrderStatusWords {
  OrderStatusWords._();

  static String label(BuildContext context, String status) {
    final l10n = AppLocalizations.of(context)!;
    return switch (status.toUpperCase()) {
      'PENDING' => l10n.stPending,
      'CONFIRMED' => l10n.stConfirmed,
      'IN_PROGRESS' => l10n.stInProgress,
      'READY' => l10n.stReady,
      'DELIVERED' => l10n.stDelivered,
      'CANCELLED' => l10n.stCancelled,
      'RETURNED' => l10n.stReturned,
      _ => status,
    };
  }

  static Color color(String status) => switch (status.toUpperCase()) {
        'PENDING' || 'CONFIRMED' => TpColors.statusNew,
        'IN_PROGRESS' => TpColors.statusStitching,
        'READY' => TpColors.statusReady,
        'DELIVERED' => TpColors.statusDone,
        'CANCELLED' || 'RETURNED' => TpColors.late,
        _ => TpColors.inkMuted,
      };

  static IconData icon(String status) => switch (status.toUpperCase()) {
        'PENDING' || 'CONFIRMED' => Icons.fiber_new_rounded,
        'IN_PROGRESS' => Icons.content_cut_rounded,
        'READY' => Icons.check_circle_rounded,
        'DELIVERED' => Icons.handshake_rounded,
        _ => Icons.cancel_rounded,
      };

  /// The status one tap moves an order to, or null when it's finished.
  static String? next(String status) => switch (status.toUpperCase()) {
        'PENDING' || 'CONFIRMED' => 'IN_PROGRESS',
        'IN_PROGRESS' => 'READY',
        'READY' => 'DELIVERED',
        _ => null,
      };

  /// The words on the one-tap button, e.g. "तैयार हो गया".
  static String nextLabel(BuildContext context, String status) {
    final l10n = AppLocalizations.of(context)!;
    return switch (next(status)) {
      'IN_PROGRESS' => l10n.nextStartStitching,
      'READY' => l10n.nextMarkReady,
      'DELIVERED' => l10n.nextHandOver,
      _ => '',
    };
  }

  static IconData nextIcon(String status) => switch (next(status)) {
        'IN_PROGRESS' => Icons.content_cut_rounded,
        'READY' => Icons.check_rounded,
        _ => Icons.handshake_rounded,
      };
}
