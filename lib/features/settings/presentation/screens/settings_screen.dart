import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/design_system/design_system.dart';
import '../../../../core/enums/enums.dart';
import '../../../../core/extensions/extensions.dart';
import '../../../../core/network/network.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../generated/assets.gen.dart';
import '../../../../injection_container.dart';
import '../../../auth/presentation/args/vehicle_details_args.dart';
import '../../../auth/presentation/bloc/logout/logout_cubit.dart';
import '../../../auth/presentation/screens/vehicle_details_screen.dart';
import '../../../chat/presentation/bloc/unread_chats/unread_chats_cubit.dart';
import '../../../chat/presentation/screens/conversations_screen.dart';
import '../../../chat/presentation/widgets/chat_unread_badge.dart';
import '../../../static_pages/presentation/screens/static_page_screen.dart';
import '../bloc/delete_account/delete_account_cubit.dart';
import '../bloc/settings/settings_cubit.dart';
import '../widgets/settings_header.dart';
import '../widgets/settings_menu_tile.dart';
import 'change_password_screen.dart';
import 'driver_details_screen.dart';

/// Settings tab: dark header with the driver's photo, name and email, then
/// the menu cards.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  static const String routeName = '/settings';

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(create: (_) => getIt<SettingsCubit>()),
      BlocProvider(create: (_) => getIt<LogoutCubit>()),
      BlocProvider(create: (_) => getIt<DeleteAccountCubit>()),
      // TODO(next-phase): inbox muted (AppConstants.messagesInboxEnabled).
      if (AppConstants.messagesInboxEnabled)
        BlocProvider(
          create: (_) {
            final cubit = getIt<UnreadChatsCubit>();
            unawaited(cubit.load());
            return cubit;
          },
        ),
    ],
    child: const _SettingsView(),
  );
}

class _SettingsView extends StatelessWidget {
  const _SettingsView();

  void _openStaticPage(BuildContext context, StaticPage page) =>
      unawaited(context.push(StaticPageScreen.routeName, extra: page));

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final items = <(Key, String, String, VoidCallback?)>[
      (
        SettingsWidgetKeys.driverDetailsTile,
        Assets.svgs.profileCircle.path,
        l10n.kDriverDetails,
        () async {
          await context.push(DriverDetailsScreen.routeName);
          // Driver Details saves to the session; show it (no API call).
          if (context.mounted) context.read<SettingsCubit>().syncFromSession();
        },
      ),
      (
        SettingsWidgetKeys.vehicleDetailsTile,
        Assets.svgs.vehicleDetails.path,
        l10n.kVehicleDetails,
        () async {
          final driver = context.read<SettingsCubit>().state;
          if (driver == null) return;
          await context.push(
            VehicleDetailsScreen.settingsRouteName,
            extra: VehicleDetailsArgs.edit(driver: driver),
          );
          // Vehicle Details saves to the session; reopening must show it.
          if (context.mounted) context.read<SettingsCubit>().syncFromSession();
        },
      ),
      (
        SettingsWidgetKeys.changePasswordTile,
        Assets.svgs.lock.path,
        l10n.kChangePassword,
        () => context.push(ChangePasswordScreen.routeName),
      ),
      (
        SettingsWidgetKeys.disclaimerTile,
        Assets.svgs.warning.path,
        l10n.kDisclaimer,
        () => _openStaticPage(context, StaticPage.disclaimer),
      ),
      (
        SettingsWidgetKeys.termsTile,
        Assets.svgs.termsAndConditions.path,
        l10n.kTermsAndConditions,
        () => _openStaticPage(context, StaticPage.termsAndConditions),
      ),
      // TODO(icon): privacy policy, refund policy, copyright and help icons;
      // the document icon stands in until they are provided.
      (
        SettingsWidgetKeys.privacyPolicyTile,
        Assets.svgs.termsAndConditions.path,
        l10n.kPrivacyPolicy,
        () => _openStaticPage(context, StaticPage.privacyPolicy),
      ),
      (
        SettingsWidgetKeys.refundPolicyTile,
        Assets.svgs.termsAndConditions.path,
        l10n.kRefundPolicy,
        () => _openStaticPage(context, StaticPage.refundPolicy),
      ),
      (
        SettingsWidgetKeys.copyrightTile,
        Assets.svgs.termsAndConditions.path,
        l10n.kCopyright,
        () => _openStaticPage(context, StaticPage.copyright),
      ),
      (
        SettingsWidgetKeys.helpTile,
        Assets.svgs.termsAndConditions.path,
        l10n.kHelp,
        () => _openStaticPage(context, StaticPage.help),
      ),
    ];
    return BlocListener<DeleteAccountCubit, DeleteAccountState>(
      listenWhen: (previous, current) => previous != current,
      listener: _onDeleteAccountStatus,
      child: AppLoadingOverlayListener<LogoutCubit, ApiStatus>(
        isLoading: (status) => status.isLoading,
        child:
            AppLoadingOverlayListener<DeleteAccountCubit, DeleteAccountState>(
              isLoading: (state) => state.apiStatus.isLoading,
              child: AnnotatedRegion<SystemUiOverlayStyle>(
                value: AppSystemUi.light,
                child: Scaffold(
                  key: SettingsWidgetKeys.page,
                  backgroundColor: colors.surface,
                  body: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SettingsHeader(
                        title: l10n.kSettings,
                        driver: context.watch<SettingsCubit>().state,
                      ),
                      Expanded(
                        child: SingleChildScrollView(
                          key: SettingsWidgetKeys.scrollView,
                          // Last tile clears the frosted nav bar.
                          padding: AppSpacing.screenWithVertical.add(
                            EdgeInsets.only(bottom: context.bottomInset),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              // TODO(next-phase): Messages tile hidden.
                              if (AppConstants.messagesInboxEnabled) ...[
                                const _MessagesTile(),
                                AppSpacing.vGapSmd,
                              ],
                              for (final (key, icon, title, onTap)
                                  in items) ...[
                                SettingsMenuTile(
                                  key: key,
                                  iconPath: icon,
                                  title: title,
                                  onTap: onTap,
                                ),
                                AppSpacing.vGapSmd,
                              ],
                              SettingsMenuTile(
                                key: SettingsWidgetKeys.deleteAccountTile,
                                iconPath: Assets.svgs.bin.path,
                                title: l10n.kDeleteAccount,
                                muted: false,
                                showChevron: false,
                                onTap: () => _confirmDeleteAccount(context),
                              ),
                              AppSpacing.vGapSmd,
                              SettingsMenuTile(
                                key: SettingsWidgetKeys.logoutButton,
                                iconPath: Assets.svgs.logout.path,
                                title: l10n.kLogout,
                                muted: false,
                                showChevron: false,
                                onTap: () => _confirmLogout(context),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
      ),
    );
  }
}

Future<void> _confirmDeleteAccount(BuildContext context) async {
  final l10n = context.l10n;
  final deleteAccount = context.read<DeleteAccountCubit>();
  final confirmed = await AppDialog.show(
    context,
    icon: UniversalImage(path: Assets.svgs.cross.path),
    title: l10n.kDeleteAccountTitle,
    message: l10n.kDeleteAccountMessage,
    confirmLabel: l10n.kDeleteAccount,
    cancelLabel: l10n.kCancel,
    tone: AppDialogTone.neutral,
  );
  if (confirmed) await deleteAccount.deleteAccount();
}

/// Success clears the session (the router then shows Welcome).
void _onDeleteAccountStatus(BuildContext context, DeleteAccountState state) {
  if (state.apiStatus.isError) {
    alertService.showErrorMessage(state.errorMessage ?? '');
  }
  if (state.apiStatus.isSuccess) {
    final message = state.successMessage ?? '';
    alertService.showSuccessMessage(
      message.isEmpty ? context.l10n.kAccountDeleted : message,
    );
  }
}

Future<void> _confirmLogout(BuildContext context) async {
  final l10n = context.l10n;
  final logout = context.read<LogoutCubit>();
  final confirmed = await AppDialog.show(
    context,
    // The provided icon is gold (menu row); the dialog shows it red.
    icon: UniversalImage(
      path: Assets.svgs.logout.path,
      color: context.colors.error,
    ),
    title: l10n.kLogoutTitle,
    message: l10n.kLogoutMessage,
    confirmLabel: l10n.kLogout,
    ringedIcon: false,
  );
  if (confirmed) await logout.logout();
}

/// Messages, with the count of chats holding unread messages. The count is
/// refreshed after the inbox is left.
class _MessagesTile extends StatelessWidget {
  const _MessagesTile();

  @override
  Widget build(BuildContext context) =>
      BlocSelector<UnreadChatsCubit, int, int>(
        selector: (count) => count,
        builder: (context, count) => SettingsMenuTile(
          key: SettingsWidgetKeys.messagesTile,
          iconPath: Assets.svgs.message.path,
          title: context.l10n.kMessages,
          trailing: ChatUnreadBadge(
            key: SettingsWidgetKeys.messagesUnreadBadge,
            count: count,
          ),
          onTap: () async {
            final unread = context.read<UnreadChatsCubit>();
            await context.push(ConversationsScreen.routeName);
            await unread.refresh();
          },
        ),
      );
}
