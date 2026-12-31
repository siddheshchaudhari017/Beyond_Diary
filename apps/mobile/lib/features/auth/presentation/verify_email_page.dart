import 'package:beyond_diary/app/router.dart';
import 'package:beyond_diary/core/design/app_tokens.dart';
import 'package:beyond_diary/core/design/components/app_button.dart';
import 'package:beyond_diary/core/design/components/app_notice.dart';
import 'package:beyond_diary/core/design/components/app_page.dart';
import 'package:beyond_diary/core/network/api_exception.dart';
import 'package:beyond_diary/features/auth/data/auth_repository.dart';
import 'package:beyond_diary/features/auth/presentation/auth_form.dart';
import 'package:beyond_diary/features/profile/profile.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class VerifyEmailPage extends ConsumerStatefulWidget {
  const VerifyEmailPage({super.key});

  @override
  ConsumerState<VerifyEmailPage> createState() => _VerifyEmailPageState();
}

class _VerifyEmailPageState extends ConsumerState<VerifyEmailPage>
    with AuthFormState<VerifyEmailPage> {
  final _code = TextEditingController();

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  void _leave() =>
      context.canPop() ? context.pop() : context.go(AppRoutes.home);

  Future<void> _verify() async {
    final done = await submit(
      () => ref.read(authRepositoryProvider).verifyEmail(_code.text),
      messages: {ApiException.invalid: l10n.errorWrongCode},
    );
    if (!done || !mounted) return;
    ref.invalidate(profileProvider);
    showAppMessage(context, l10n.verifyDone);
    _leave();
  }

  Future<void> _sendAgain() async {
    final sent = await submit(
      ref.read(authRepositoryProvider).resendVerification,
      messages: {ApiException.rateLimited: l10n.errorCodeTooSoon},
      validate: false,
    );
    if (sent && mounted) showAppMessage(context, l10n.codeSent);
  }

  @override
  Widget build(BuildContext context) {
    final email = ref.watch(profileProvider).value?.email;
    return AppPage(
      children: [
        Form(
          key: formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AuthHeading(
                title: l10n.verifyTitle,
                body: email == null
                    ? l10n.verifyBodyNoEmail
                    : l10n.verifyBody(email),
              ),
              FormErrorSlot(formError),
              CodeField(
                controller: _code,
                validator: checkCode,
                onSubmitted: (_) => sendByKeyboard(_verify),
              ),
              const SizedBox(height: AppSpacing.xl),
              AppButton(
                label: l10n.verifyAction,
                loading: sentByKeyboard,
                onPressed: _verify,
              ),
              const SizedBox(height: AppSpacing.md),
              AppButton(
                label: l10n.sendAgain,
                style: AppButtonStyle.secondary,
                onPressed: _sendAgain,
              ),
              const SizedBox(height: AppSpacing.sm),
              Align(
                child: AppButton(
                  label: l10n.verifyLater,
                  style: AppButtonStyle.text,
                  onPressed: () {
                    _leave();
                    return null;
                  },
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
