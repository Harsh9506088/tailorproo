import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:tailorproo/Screens/Profile/Data/Repository/ProfileRepository.dart';

import '../../../Core/Theme/tokens.dart';
import '../../../Core/UI/tp_widgets.dart';
import '../../../Widget/AppHeader.dart';
import '../../../Constants/AppSizeClass.dart';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../Core/Network/api_client.dart';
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
      create: (_) => ProfileBloc(ProfileRepository(ApiClient()))..add(const ProfileRequested()),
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
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        body: Column(
          children: [
            AppHeader(sizes: sizes, title: l10n.profileTitle),
            Expanded(
              child: BlocBuilder<ProfileBloc, ProfileState>(
                builder: (context, state) {
                  if (state.status == ProfileStatus.loading || state.status == ProfileStatus.initial) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (state.status == ProfileStatus.failure) {
                    return Center(
                      child: ErrorNote(
                        message: state.errorMessage ?? l10n.failedToLoadProfile,
                        retryLabel: l10n.retry,
                        onRetry: () => context.read<ProfileBloc>().add(const ProfileRequested()),
                      ),
                    );
                  }

                  final profile = state.profile!;
                  final shop = profile.shop;
                  final logo = shop?.logo;
                  final hasLogo = logo != null && logo.isNotEmpty;

                  return ListView(
                    padding: const EdgeInsets.only(bottom: TpSpace.xl),
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(TpSpace.gutter, TpSpace.xs, TpSpace.gutter, TpSpace.m),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 32,
                              backgroundColor: TpColors.brandTint,
                              backgroundImage: hasLogo ? NetworkImage(logo) : null,
                              child: hasLogo
                                  ? null
                                  : const Icon(Icons.storefront_outlined, color: TpColors.brandDeep, size: 30),
                            ),
                            const SizedBox(width: TpSpace.m),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(shop?.name ?? profile.name, style: TpText.heading()),
                                  Text(profile.name, style: TpText.body(color: TpColors.inkMuted)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      GroupedRows(
                        children: [
                          FactRow(label: l10n.phoneLabel, value: profile.mobileNumber),
                          FactRow(label: l10n.shopIdLabel, value: profile.shopId.toString()),
                          FactRow(
                            label: l10n.statusLabel,
                            value: profile.isActive ? l10n.activeStatus : l10n.inactiveStatus,
                            valueColor: profile.isActive ? TpColors.statusReady : TpColors.late,
                          ),
                          if ((shop?.address ?? '').trim().isNotEmpty)
                            FactRow(label: l10n.addressLabel, value: shop!.address!.trim()),
                        ],
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(TpSpace.gutter, TpSpace.l, TpSpace.gutter, 0),
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            final updated = await Navigator.of(context).push<ProfileModel>(
                              MaterialPageRoute(builder: (_) => EditProfileScreen(profile: profile)),
                            );
                            if (updated != null && context.mounted) {
                              context.read<ProfileBloc>().add(const ProfileRequested());
                            }
                          },
                          icon: const Icon(Icons.edit_outlined),
                          label: Text(l10n.editProfile),
                          style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(56)),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
