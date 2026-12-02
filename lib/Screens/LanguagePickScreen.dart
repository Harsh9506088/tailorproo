import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tailorproo/Core/Theme/AppFonts.dart';

import '../AppColors.dart';
import '../Constants/Local/LocaleCubit.dart';

/// First thing a new user sees: pick Hindi or English with one big tap.
///
/// Everything here is written in both languages at once, because we don't
/// know yet which one the person reads.
class LanguagePickScreen extends StatelessWidget {
  const LanguagePickScreen({super.key, required this.onPicked});

  /// Called after the choice is saved, to carry on to login or the dashboard.
  final VoidCallback onPicked;

  Future<void> _pick(BuildContext context, String code) async {
    await context.read<LocaleCubit>().changeLocale(code);
    onPicked();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(flex: 2),
              Center(
                child: ClipOval(
                  child: Image.asset('assets/appicon/appicon.png', width: 96, height: 96),
                ),
              ),
              const SizedBox(height: 28),
              Text(
                'अपनी भाषा चुनें',
                textAlign: TextAlign.center,
                style: AppFonts.style(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: AppColors.black,
                ),
              ),
              Text(
                'Choose your language',
                textAlign: TextAlign.center,
                style: AppFonts.style(
                  fontSize: 18,
                  color: AppColors.black.withValues(alpha: 0.65),
                ),
              ),
              const Spacer(),
              _LanguageButton(
                big: 'हिंदी',
                small: 'Hindi',
                filled: true,
                onTap: () => _pick(context, 'hi'),
              ),
              const SizedBox(height: 16),
              _LanguageButton(
                big: 'English',
                small: 'अंग्रेज़ी',
                filled: false,
                onTap: () => _pick(context, 'en'),
              ),
              const Spacer(flex: 2),
              Text(
                'बाद में सेटिंग्स में बदल सकते हैं · You can change this later in Settings',
                textAlign: TextAlign.center,
                style: AppFonts.style(
                  fontSize: 14,
                  color: AppColors.black.withValues(alpha: 0.6),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

class _LanguageButton extends StatelessWidget {
  const _LanguageButton({
    required this.big,
    required this.small,
    required this.filled,
    required this.onTap,
  });

  final String big;
  final String small;
  final bool filled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fg = filled ? AppColors.white : AppColors.primaryDark;

    return Material(
      color: filled ? AppColors.primary : AppColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: filled
            ? BorderSide.none
            : const BorderSide(color: AppColors.primary, width: 2),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 88),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        big,
                        style: AppFonts.style(
                          fontSize: 28,
                          fontWeight: FontWeight.w700,
                          color: fg,
                          height: 1.2,
                        ),
                      ),
                      Text(
                        small,
                        style: AppFonts.style(
                          fontSize: 16,
                          color: fg.withValues(alpha: 0.8),
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.arrow_forward_rounded, color: fg, size: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
