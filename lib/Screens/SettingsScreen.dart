import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import '../AppColors.dart';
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
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text(
          l10n.logoutTitle,
          style: GoogleFonts.inter(fontWeight: FontWeight.w700),
        ),
        content: Text(
          l10n.logoutConfirm,
          style: GoogleFonts.inter(color: AppColors.black.withValues(alpha: 0.65)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(
              l10n.cancel,
              style: GoogleFonts.inter(color: AppColors.black.withValues(alpha: 0.6)),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(
              l10n.logoutTitle,
              style: GoogleFonts.inter(
                color: Colors.red.shade600,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    if (!context.mounted) return;

    await SessionManager.clearSession();

    if (!context.mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final sizes = AppSizes.of(context);
    final l10n = AppLocalizations.of(context)!;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Column(
          children: [
            _Header(sizes: sizes),
            Expanded(
              child: SafeArea(
                top: false,
                bottom: false,
                child: ListView(
                  padding: EdgeInsets.fromLTRB(
                    sizes.horizontalPadding,
                    sizes.cardSpacing * 1.3,
                    sizes.horizontalPadding,
                    sizes.cardSpacing,
                  ),
                  children: [
                    _SettingsTile(
                      icon: Icons.person_rounded,
                      title: l10n.profileTitle,
                      subtitle: l10n.profileSubtitle,
                      sizes: sizes,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => const ProfileScreen(),
                          ),
                        );
                      },
                    ),
                    SizedBox(height: sizes.cardSpacing * 0.7),
                    _SettingsTile(
                      icon: Icons.straighten_rounded,
                      title: l10n.actionMeasurement,
                      subtitle: l10n.measurementSubtitle,
                      sizes: sizes,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => const MeasurementScreen(),
                          ),
                        );
                      },
                    ),
                    SizedBox(height: sizes.cardSpacing * 1.5),
                    _SettingsTile(
                      icon: Icons.logout_rounded,
                      title: l10n.logoutTitle,
                      subtitle: l10n.logoutSubtitle,
                      sizes: sizes,
                      isDestructive: true,
                      onTap: () => _confirmLogout(context),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Header — same gradient style, no back button (it's a tab root).
// Settings icon replaced with the expanded EN/हिन्दी language toggle,
// same pill widget used on LoginScreen.
// ---------------------------------------------------------------------------
class _Header extends StatelessWidget {
  final AppSizes sizes;

  const _Header({required this.sizes});

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.of(context).padding.top;
    final l10n = AppLocalizations.of(context)!;

    return ClipRRect(
      borderRadius: const BorderRadius.only(
        bottomLeft: Radius.circular(32),
        bottomRight: Radius.circular(32),
      ),
      child: Container(
        padding: EdgeInsets.fromLTRB(
          sizes.horizontalPadding,
          topInset + 16,
          sizes.horizontalPadding,
          28,
        ),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: AppColors.headerGradient,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                l10n.settingsTitle,
                style: GoogleFonts.inter(
                  color: AppColors.primary,
                  fontSize: sizes.titleFontSize,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const _LanguageToggle(),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// EN / HI pill toggle — reads + writes LocaleCubit. Same widget/pattern
// as LoginScreen's _LanguageToggle, duplicated here so SettingsScreen
// has no cross-file widget dependency on the Auth screen.
// ---------------------------------------------------------------------------
class _LanguageToggle extends StatelessWidget {
  const _LanguageToggle();

  @override
  Widget build(BuildContext context) {
    final currentCode = context.watch<LocaleCubit>().state.languageCode;

    Widget pill(String code, String label) {
      final isSelected = currentCode == code;
      return GestureDetector(
        onTap: () => context.read<LocaleCubit>().changeLocale(code),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primary : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected ? AppColors.primary : Colors.grey.shade300,
              width: 1,
            ),
          ),
          child: Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: isSelected ? AppColors.white : Colors.grey.shade700,
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          pill('en', 'English'),
          const SizedBox(width: 4),
          pill('hi', 'हिन्दी'),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// One settings row — icon, title + subtitle, chevron. Supports a
// destructive style (red tones) for actions like Logout.
// ---------------------------------------------------------------------------
class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final AppSizes sizes;
  final VoidCallback onTap;
  final bool isDestructive;

  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.sizes,
    required this.onTap,
    this.isDestructive = false,
  });

  @override
  Widget build(BuildContext context) {
    final iconColor = isDestructive
        ? Colors.red.shade600
        : AppColors.primaryDark;
    final iconBg = isDestructive
        ? Colors.red.shade50
        : AppColors.primary.withValues(alpha: 0.18);
    final titleColor = isDestructive ? Colors.red.shade600 : AppColors.black;

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: AppColors.shadow,
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  icon,
                  color: iconColor,
                  size: sizes.iconSize * 0.55,
                ),
              ),
              SizedBox(width: sizes.cardSpacing),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.inter(
                        color: titleColor,
                        fontSize: sizes.labelFontSize + 2,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: GoogleFonts.inter(
                        color: AppColors.black.withValues(alpha: 0.5),
                        fontSize: sizes.labelFontSize - 1,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: AppColors.black.withValues(alpha: 0.3),
                size: sizes.iconSize * 0.55,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
