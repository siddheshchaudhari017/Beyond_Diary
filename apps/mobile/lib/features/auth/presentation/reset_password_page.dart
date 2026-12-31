import 'package:beyond_diary/app/router.dart';
import 'package:beyond_diary/core/design/app_icons.dart';
import 'package:beyond_diary/core/design/app_tokens.dart';
import 'package:beyond_diary/core/design/components/app_button.dart';
import 'package:beyond_diary/core/design/components/app_notice.dart';
import 'package:beyond_diary/core/design/components/app_page.dart';
import 'package:beyond_diary/core/design/components/app_text_field.dart';
import 'package:beyond_diary/core/network/api_exception.dart';
import 'package:beyond_diary/features/auth/data/auth_repository.dart';
import 'package:beyond_diary/features/auth/presentation/auth_form.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// First asks for the email, then for the code and a new password.
class ResetPasswordPage extends ConsumerStatefulWidget {
  const ResetPasswordPage({super.key});

  @override
  ConsumerState<ResetPasswordPage> createState() => _ResetPasswordPageState();
}

class _ResetPasswordPageState extends ConsumerState<ResetPasswordPage>
    with AuthFormState<ResetPasswordPage> {
  final _email = TextEditingController();
  final _code = TextEditingController();
  final _password = TextEditingController();
  bool _codeSent = false;

  @override
  void dispose() {
    _email.dispose();
    _code.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _sendCode() async {
    final sent = await submit(
      () => ref
          .read(authRepositoryProvider)
          .requestPasswordReset(_email.text.trim()),
    );
    if (sent && mounted) setState(() => _codeSent = true);
  }

  Future<void> _reset() async {
    final done = await submit(
      () => ref
          .read(authRepositoryProvider)
          .resetPassword(
            email: _email.text.trim(),
            code: _code.text,
            newPassword: _password.text,
          ),
      messages: {ApiException.invalid: l10n.errorWrongCode},
    );
    if (!done || !mounted) return;
    showAppMessage(context, l10n.resetDone);
    context.go(AppRoutes.logIn);
  }

  @override
  Widget build(BuildContext context) => AppPage(
    title: l10n.resetTitle,
    children: [
      Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              _codeSent
                  ? l10n.resetCodeBody(_email.text.trim())
                  : l10n.resetBody,
            ),
            const SizedBox(height: AppSpacing.xl),
            FormErrorSlot(formError),
            if (!_codeSent) ...[
              AppTextField(
                key: const ValueKey('email'),
                label: l10n.fieldEmail,
                icon: AppIcons.email,
                controller: _email,
                validator: checkEmail,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.email],
                onSubmitted: (_) => sendByKeyboard(_sendCode),
              ),
              const SizedBox(height: AppSpacing.xl),
              AppButton(
                key: const ValueKey('send'),
                label: l10n.resetSendCode,
                loading: sentByKeyboard,
                onPressed: _sendCode,
              ),
            ] else ...[
              CodeField(
                key: const ValueKey('code'),
                controller: _code,
                validator: checkCode,
              ),
              const SizedBox(height: AppSpacing.lg),
              AppTextField(
                label: l10n.resetNewPassword,
                hint: l10n.passwordHint,
                icon: AppIcons.password,
                controller: _password,
                validator: checkNewPassword,
                isPassword: true,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.newPassword],
                onSubmitted: (_) => sendByKeyboard(_reset),
              ),
              const SizedBox(height: AppSpacing.xl),
              AppButton(
                key: const ValueKey('save'),
                label: l10n.resetAction,
                loading: sentByKeyboard,
                onPressed: _reset,
              ),
              const SizedBox(height: AppSpacing.sm),
              Align(
                child: AppButton(
                  label: l10n.resetOtherEmail,
                  style: AppButtonStyle.text,
                  onPressed: () {
                    setState(() {
                      _codeSent = false;
                      formError = null;
                    });
                    return null;
                  },
                ),
              ),
            ],
          ],
        ),
      ),
    ],
  );
}
