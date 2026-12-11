import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/design_system/design_system.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../auth/domain/entities/driver_entity.dart';

/// Dark header with the centred title, the driver's photo, name and email
/// (design: Settings tab). Draws behind the status bar.
class SettingsHeader extends StatelessWidget {
  const SettingsHeader({required this.title, this.driver, super.key});

  final String title;
  final DriverEntity? driver;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final name = driver?.fullName.trim() ?? '';
    final email = driver?.email.trim() ?? '';
    return ColoredBox(
      color: colors.inverseSurface,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: AppSpacing.screen,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // A minimum, so the title isn't cut off at very large text.
              ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: AppSizes.tabAppBarHeight,
                ),
                child: Center(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.titleMedium?.copyWith(
                      color: colors.onInverseSurface,
                    ),
                  ),
                ),
              ),
              Row(
                children: [
                  AppAvatar(
                    key: SettingsWidgetKeys.avatarImage,
                    size: AppSizes.avatarLg,
                    imageUrl: driver?.profilePic,
                  ),
                  AppSpacing.hGapMd,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name.isEmpty ? AppStrings.emptyValue : name,
                          key: SettingsWidgetKeys.nameText,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.text.headlineSmall?.copyWith(
                            color: colors.onInverseSurface,
                          ),
                        ),
                        if (email.isNotEmpty) ...[
                          AppSpacing.vGapXs,
                          Text(
                            email,
                            key: SettingsWidgetKeys.emailText,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.text.bodyLarge?.copyWith(
                              color: colors.onInverseSurface.withValues(
                                alpha: AppOpacity.mediumEmphasis,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
              AppSpacing.vGapLg,
            ],
          ),
        ),
      ),
    );
  }
}
