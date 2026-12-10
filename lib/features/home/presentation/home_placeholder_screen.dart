import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/app_dialogs.dart';
import '../../authentication/application/auth_controller.dart';

/// Phase 1 authenticated landing shell.
///
/// Confirms that customer authentication, profile initialization, secure
/// session persistence, and logout are operational. Full dashboard, merchant
/// discovery, NFC, activity, and rewards screens are scheduled for Phases 2-4.
class HomePlaceholderScreen extends ConsumerWidget {
  const HomePlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authControllerProvider);
    final customer = authState.customer;
    final session = authState.session;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Triarch Loyalty'),
        actions: [
          IconButton(
            tooltip: 'Sign Out',
            icon: const Icon(Icons.logout_rounded),
            onPressed: authState.isBusy
                ? null
                : () async {
                    final confirmed = await AppDialogs.confirm(
                      context,
                      title: 'Sign out?',
                      message:
                          'You will need to verify your mobile number again to '
                          'access your loyalty memberships.',
                      confirmLabel: 'Sign Out',
                    );
                    if (confirmed) {
                      await ref.read(authControllerProvider.notifier).logout();
                    }
                  },
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: AppSpacing.screenPadding,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AppCard(
                    backgroundColor: AppColors.navy900,
                    borderColor: AppColors.navy900,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Hello, ${customer?.fullName ?? 'Customer'}',
                          style: textTheme.headlineMedium?.copyWith(
                            color: AppColors.white,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Row(
                          children: [
                            const Icon(
                              Icons.verified_rounded,
                              size: 18,
                              color: AppColors.teal500,
                            ),
                            const SizedBox(width: AppSpacing.xs),
                            Text(
                              customer?.mobileNumber ?? '',
                              style: textTheme.bodyMedium?.copyWith(
                                color: AppColors.navy100,
                              ),
                            ),
                          ],
                        ),
                        if (session?.isMockSession == true) ...[
                          const SizedBox(height: AppSpacing.sm),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.sm,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.teal600.withValues(alpha: 0.25),
                              borderRadius: BorderRadius.circular(
                                AppSpacing.radiusFull,
                              ),
                            ),
                            child: Text(
                              'Mock Auth Session (Phase 1)',
                              style: textTheme.labelMedium?.copyWith(
                                color: AppColors.teal100,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Phase 1 Foundation Ready',
                          style: textTheme.titleLarge,
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          'Authentication, secure session storage, and '
                          'customer profile initialization are active. '
                          'Upcoming phases will add:',
                          style: textTheme.bodyMedium,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        const _UpcomingItem(
                          'Phase 2: Customer Dashboard & Merchant Discovery',
                        ),
                        const _UpcomingItem(
                          'Phase 3: NFC Merchant Identification & Request Flow',
                        ),
                        const _UpcomingItem(
                          'Phase 4: Loyalty Activity & Rewards Redemption',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  AppButton(
                    label: 'Sign Out',
                    variant: AppButtonVariant.secondary,
                    isLoading: authState.isBusy,
                    icon: Icons.logout_rounded,
                    onPressed: () =>
                        ref.read(authControllerProvider.notifier).logout(),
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

class _UpcomingItem extends StatelessWidget {
  const _UpcomingItem(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          const Icon(
            Icons.schedule_outlined,
            size: 16,
            color: AppColors.teal700,
          ),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}
