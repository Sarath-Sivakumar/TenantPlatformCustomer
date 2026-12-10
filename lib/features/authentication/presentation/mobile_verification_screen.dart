import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utilities/validators.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../application/auth_controller.dart';

class MobileVerificationScreen extends ConsumerStatefulWidget {
  const MobileVerificationScreen({super.key});

  @override
  ConsumerState<MobileVerificationScreen> createState() =>
      _MobileVerificationScreenState();
}

class _MobileVerificationScreenState
    extends ConsumerState<MobileVerificationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _otpController = TextEditingController();
  Timer? _resendTimer;
  int _secondsRemaining = 30;

  @override
  void initState() {
    super.initState();
    final initialSeconds =
        ref.read(authControllerProvider).pendingChallenge?.resendAfterSeconds ??
            30;
    _startCountdown(initialSeconds);
  }

  @override
  void dispose() {
    _resendTimer?.cancel();
    _otpController.dispose();
    super.dispose();
  }

  void _startCountdown(int seconds) {
    _resendTimer?.cancel();
    setState(() => _secondsRemaining = seconds);
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_secondsRemaining <= 1) {
        timer.cancel();
        setState(() => _secondsRemaining = 0);
      } else {
        setState(() => _secondsRemaining -= 1);
      }
    });
  }

  Future<void> _verify() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    await ref
        .read(authControllerProvider.notifier)
        .verifyOtp(otpCode: _otpController.text.trim());
  }

  Future<void> _resend() async {
    await ref.read(authControllerProvider.notifier).resendOtp();
    final seconds =
        ref.read(authControllerProvider).pendingChallenge?.resendAfterSeconds ??
            30;
    _startCountdown(seconds);
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    final challenge = authState.pendingChallenge;
    final textTheme = Theme.of(context).textTheme;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !authState.isBusy) {
          ref.read(authControllerProvider.notifier).cancelVerification();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Verify Mobile Number'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: authState.isBusy
                ? null
                : () => ref
                    .read(authControllerProvider.notifier)
                    .cancelVerification(),
          ),
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: AppSpacing.screenPadding,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Enter verification code',
                        style: textTheme.headlineMedium,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        challenge != null
                            ? 'We sent a 6-digit code to ${challenge.mobileNumber}.'
                            : 'Enter the 6-digit verification code.',
                        style: textTheme.bodyMedium,
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      if (challenge?.demoOtpHint != null) ...[
                        Container(
                          padding: const EdgeInsets.all(AppSpacing.sm),
                          decoration: BoxDecoration(
                            color: AppColors.teal50,
                            borderRadius: AppSpacing.borderRadiusMd,
                            border: Border.all(
                              color: AppColors.teal600.withValues(alpha: 0.3),
                            ),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.science_outlined,
                                color: AppColors.teal700,
                                size: 20,
                              ),
                              const SizedBox(width: AppSpacing.xs),
                              Expanded(
                                child: Text(
                                  'Mock Mode Code: ${challenge!.demoOtpHint}',
                                  style: textTheme.bodyMedium?.copyWith(
                                    color: AppColors.teal700,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                      ],
                      if (authState.errorMessage != null) ...[
                        Container(
                          padding: const EdgeInsets.all(AppSpacing.sm),
                          decoration: BoxDecoration(
                            color: AppColors.errorLight,
                            borderRadius: AppSpacing.borderRadiusMd,
                          ),
                          child: Text(
                            authState.errorMessage!,
                            style: textTheme.bodyMedium?.copyWith(
                              color: AppColors.error,
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                      ],
                      if (authState.infoMessage != null) ...[
                        Container(
                          padding: const EdgeInsets.all(AppSpacing.sm),
                          decoration: BoxDecoration(
                            color: AppColors.infoLight,
                            borderRadius: AppSpacing.borderRadiusMd,
                          ),
                          child: Text(
                            authState.infoMessage!,
                            style: textTheme.bodyMedium?.copyWith(
                              color: AppColors.info,
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                      ],
                      AppTextField(
                        label: '6-Digit Verification Code',
                        controller: _otpController,
                        hintText: '123456',
                        keyboardType: TextInputType.number,
                        textInputAction: TextInputAction.done,
                        maxLength: 6,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        prefixIcon: const Icon(Icons.verified_user_outlined),
                        validator: Validators.validateOtpCode,
                        onFieldSubmitted: (_) => _verify(),
                        enabled: !authState.isBusy,
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      AppButton(
                        label: 'Verify & Continue',
                        isLoading: authState.isBusy,
                        onPressed: _verify,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Center(
                        child: _secondsRemaining > 0
                            ? Text(
                                'Resend code in ${_secondsRemaining}s',
                                style: textTheme.bodyMedium,
                              )
                            : TextButton(
                                onPressed: authState.isBusy ? null : _resend,
                                child: const Text('Resend Verification Code'),
                              ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
