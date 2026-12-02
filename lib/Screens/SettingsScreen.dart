import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../Core/Theme/tokens.dart';
import '../Widget/AppHeader.dart';
import '../Core/UI/tp_widgets.dart';
import '../Constants/AppSizeClass.dart';
import '../Constants/Local/LocaleCubit.dart';

import '../Core/Session/SessionManager.dart';
import '../l10n/app_localizations.dart';
import 'Auth/Screen/LoginScreen.dart';
import 'Garment/Screen/MeasurementScreen.dart';
import 'Profile/Screen/ProfileScreen.dart';

// ---------------------------------------------------------------------------
// Settings tab — root of the "Settings" bottom-nav item, so no back
// button (same as Home/Customers when embedded). Profile, Measurement,
// and Logout entries live here.
// ---------------------------------------------------------------------------

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _confirmLogout(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.logoutTitle),
        content: Text(l10n.logoutConfirm),
        actions: [
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(false), child: Text(l10n.cancel)),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: TextButton.styleFrom(foregroundColor: TpColors.late),
            child: Text(l10n.logoutTitle),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    if (!context.mounted) return;

    await SessionManager.clearSession();

    if (!context.mounted) return;
    Navigator.of(
      context,
    ).pushAndRemoveUntil(MaterialPageRoute(builder: (context) => const LoginScreen()), (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    final sizes = AppSizes.of(context);
    final l10n = AppLocalizations.of(context)!;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        body: Column(
          children: [
            AppHeader(sizes: sizes, showBackButton: false, title: l10n.settingsTitle),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.only(top: TpSpace.xs, bottom: TpSpace.xl),
                children: [
                  GroupedRows(
                    children: [
                      _SettingsTile(
                        icon: Icons.storefront_outlined,
                        title: l10n.profileTitle,
                        subtitle: l10n.profileSubtitle,
                        onTap: () =>
                            Navigator.of(context).push(MaterialPageRoute(builder: (context) => const ProfileScreen())),
                      ),
                      _SettingsTile(
                        icon: Icons.straighten_rounded,
                        title: l10n.actionMeasurement,
                        subtitle: l10n.measurementSubtitle,
                        onTap: () => Navigator.of(
                          context,
                        ).push(MaterialPageRoute(builder: (context) => const MeasurementScreen())),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(TpSpace.m, TpSpace.xs, TpSpace.xs, TpSpace.xs),
                        child: Row(
                          children: [
                            const Icon(Icons.translate_rounded, color: TpColors.inkMuted),
                            const SizedBox(width: TpSpace.m),
                            Expanded(child: Text(l10n.languageLabel, style: TpText.bodyStrong())),
                            const _LanguageToggle(),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: TpSpace.l),
                  GroupedRows(
                    children: [
                      _SettingsTile(
                        icon: Icons.logout_rounded,
                        title: l10n.logoutTitle,
                        subtitle: l10n.logoutSubtitle,
                        isDestructive: true,
                        onTap: () => _confirmLogout(context),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// हिन्दी or English, as two words; the one in use is green and bold.
class _LanguageToggle extends StatelessWidget {
  const _LanguageToggle();

  @override
  Widget build(BuildContext context) {
    final currentCode = context.watch<LocaleCubit>().state.languageCode;
    return SegmentedButton<String>(
      showSelectedIcon: false,
      segments: const [
        ButtonSegment(value: 'hi', label: Text('हिन्दी')),
        ButtonSegment(value: 'en', label: Text('English')),
      ],
      selected: {currentCode},
      onSelectionChanged: (v) {
        HapticFeedback.selectionClick();
        context.read<LocaleCubit>().changeLocale(v.first);
      },
      style: SegmentedButton.styleFrom(
        selectedBackgroundColor: TpColors.brandTint,
        selectedForegroundColor: TpColors.brandDeep,
        foregroundColor: TpColors.inkMuted,
        side: const BorderSide(color: TpColors.line),
        visualDensity: VisualDensity.compact,
      ),
    );
  }
}

/// One settings row: an icon, what it is and a line about it, an arrow.
class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool isDestructive;

  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.isDestructive = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = isDestructive ? TpColors.late : TpColors.ink;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(TpSpace.m, TpSpace.s, TpSpace.s, TpSpace.s),
        child: Row(
          children: [
            Icon(icon, color: isDestructive ? TpColors.late : TpColors.inkMuted),
            const SizedBox(width: TpSpace.m),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: TpText.bodyStrong(color: color)),
                  Text(subtitle, style: TpText.caption(color: TpColors.inkMuted)),
                ],
              ),
            ),
            if (!isDestructive) const Icon(Icons.chevron_right_rounded, color: TpColors.inkFaint),
          ],
        ),
      ),
    );
  }
}
