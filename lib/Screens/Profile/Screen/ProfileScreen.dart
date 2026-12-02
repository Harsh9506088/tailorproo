import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:tailorproo/Screens/Profile/Data/Repository/ProfileRepository.dart';

import '../../../AppColors.dart';
import '../../../Constants/AppSizeClass.dart';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/network/api_client.dart';
import '../../../l10n/app_localizations.dart';
import '../Bloc/ProfileBloc.dart';
import '../Bloc/ProfileEvent.dart';
import '../Bloc/ProfileState.dart';
import '../Data/Model/ProfileModel.dart';
import 'EditProfileScreen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
      ProfileBloc(ProfileRepository(ApiClient()))
        ..add(const ProfileRequested()),
      child: const _ProfileView(),
    );
  }
}

class _ProfileView extends StatelessWidget {
  const _ProfileView();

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
            _Header(sizes: sizes, l10n: l10n),
            Expanded(
              child: SafeArea(
                top: false,
                bottom: false,
                child: BlocBuilder<ProfileBloc, ProfileState>(
                  builder: (context, state) {
                    if (state.status == ProfileStatus.loading ||
                        state.status == ProfileStatus.initial) {
                      return const Center(
                        child: SpinKitWave(color: AppColors.primary, size: 36),
                      );
                    }

                    if (state.status == ProfileStatus.failure) {
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                state.errorMessage ??
                                    l10n.failedToLoadProfile,
                                textAlign: TextAlign.center,
                                style: GoogleFonts.inter(
                                  color: AppColors.black,
                                ),
                              ),
                              SizedBox(height: sizes.cardSpacing),
                              ElevatedButton(
                                onPressed: () => context
                                    .read<ProfileBloc>()
                                    .add(const ProfileRequested()),
                                child: Text(
                                  l10n.retry,
                                  style: const TextStyle(
                                    color: AppColors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    final profile = state.profile!;

                    return SingleChildScrollView(
                      padding: EdgeInsets.fromLTRB(
                        sizes.horizontalPadding,
                        sizes.cardSpacing * 1.5,
                        sizes.horizontalPadding,
                        sizes.cardSpacing,
                      ),
                      child: Column(
                        children: [
                          CircleAvatar(
                            radius: sizes.iconSize * 1.3,
                            backgroundColor: AppColors.primary.withValues(
                              alpha: 0.18,
                            ),
                            backgroundImage:
                            (profile.shop?.logo != null &&
                                profile.shop!.logo!.isNotEmpty)
                                ? NetworkImage(profile.shop!.logo!)
                                : null,
                            child:
                            (profile.shop?.logo == null ||
                                profile.shop!.logo!.isEmpty)
                                ? Icon(
                              Icons.person_rounded,
                              color: AppColors.primaryDark,
                              size: sizes.iconSize * 1.3,
                            )
                                : null,
                          ),
                          SizedBox(height: sizes.cardSpacing),
                          Text(
                            profile.name,
                            style: GoogleFonts.inter(
                              color: AppColors.black,
                              fontSize: sizes.titleFontSize,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            profile.role,
                            style: GoogleFonts.inter(
                              color: AppColors.black.withValues(alpha: 0.55),
                              fontSize: sizes.labelFontSize,
                            ),
                          ),
                          SizedBox(height: sizes.cardSpacing * 2),

                          _InfoTile(
                            icon: Icons.call_rounded,
                            label: l10n.phoneLabel,
                            value: profile.mobileNumber,
                            sizes: sizes,
                          ),
                          SizedBox(height: sizes.cardSpacing * 0.7),
                          _InfoTile(
                            icon: Icons.storefront_rounded,
                            label: l10n.shopIdLabel,
                            value: profile.shopId.toString(),
                            sizes: sizes,
                          ),
                          SizedBox(height: sizes.cardSpacing * 0.7),
                          _InfoTile(
                            icon: Icons.verified_user_rounded,
                            label: l10n.statusLabel,
                            value: profile.isActive
                                ? l10n.activeStatus
                                : l10n.inactiveStatus,
                            sizes: sizes,
                          ),
                          SizedBox(height: sizes.cardSpacing * 2),

                          _EditButton(sizes: sizes, l10n: l10n, profile: profile),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final AppSizes sizes;
  final AppLocalizations l10n;

  const _Header({required this.sizes, required this.l10n});

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.of(context).padding.top;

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
          22,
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
            InkWell(
              borderRadius: BorderRadius.circular(30),
              onTap: () => Navigator.of(context).maybePop(),
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.arrow_back_rounded,
                  color: Colors.white,
                  size: sizes.iconSize * 0.55,
                ),
              ),
            ),
            SizedBox(width: sizes.cardSpacing),
            Text(
              l10n.profileTitle,
              style: GoogleFonts.inter(
                color: AppColors.primary,
                fontSize: sizes.titleFontSize,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final AppSizes sizes;

  const _InfoTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.sizes,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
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
              color: AppColors.primary.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: AppColors.primaryDark,
              size: sizes.iconSize * 0.5,
            ),
          ),
          SizedBox(width: sizes.cardSpacing),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: GoogleFonts.inter(
                    color: AppColors.black.withValues(alpha: 0.5),
                    fontSize: sizes.labelFontSize - 2,
                  ),
                ),
                Text(
                  value,
                  style: GoogleFonts.inter(
                    color: AppColors.black,
                    fontSize: sizes.labelFontSize + 1,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EditButton extends StatelessWidget {
  final AppSizes sizes;
  final AppLocalizations l10n;
  final ProfileModel profile;

  const _EditButton({
    required this.sizes,
    required this.l10n,
    required this.profile,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () async {
          final updated = await Navigator.of(context).push<ProfileModel>(
            MaterialPageRoute(
              builder: (_) => EditProfileScreen(profile: profile),
            ),
          );
          if (updated != null && context.mounted) {
            context.read<ProfileBloc>().add(const ProfileRequested());
          }
        },
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.35),
                blurRadius: 12,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Center(
            child: Text(
              l10n.editProfile,
              style: GoogleFonts.inter(
                color: AppColors.white,
                fontSize: sizes.labelFontSize + 2,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ),
    );
  }
}