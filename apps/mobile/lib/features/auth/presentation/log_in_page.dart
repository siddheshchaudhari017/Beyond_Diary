import 'package:beyond_diary/app/router.dart';
import 'package:beyond_diary/core/design/app_art.dart';
import 'package:beyond_diary/core/design/app_icons.dart';
import 'package:beyond_diary/core/design/app_tokens.dart';
import 'package:beyond_diary/core/design/components/app_button.dart';
import 'package:beyond_diary/core/design/components/app_page.dart';
import 'package:beyond_diary/core/design/components/app_text_field.dart';
import 'package:beyond_diary/core/network/api_exception.dart';
import 'package:beyond_diary/features/auth/application/auth_controller.dart';
import 'package:beyond_diary/features/auth/presentation/auth_form.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Not drawn on the boards. Follows the layout of Sign Up.
class LogInPage extends ConsumerStatefulWidget {
  const LogInPage({super.key});

  @override
  ConsumerState<LogInPage> createState() => _LogInPageState();
}

class _LogInPageState extends ConsumerState<LogInPage>
    with AuthFormState<LogInPage> {
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _logIn() => submit(
    () => ref
        .read(authControllerProvider.notifier)
        .logIn(email: _email.text.trim(), password: _password.text),
    messages: {ApiException.unauthenticated: l10n.errorWrongLogin},
  );

  @override
  Widget build(BuildContext context) => AppPage(
    action: AuthSwitch(
      question: l10n.noAccount,
      action: l10n.signUpAction,
      onTap: () => context.go(AppRoutes.signUp),
    ),
    children: [
      Form(
        key: formKey,
        child: AutofillGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AuthHeading(
                title: l10n.logInTitle,
                body: l10n.logInSubtitle,
                art: AppArt.portraitPeach,
              ),
              FormErrorSlot(formError),
              AppTextField(
                label: l10n.fieldEmail,
                icon: AppIcons.email,
                controller: _email,
                validator: checkEmail,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.email],
              ),
              const SizedBox(height: AppSpacing.lg),
              AppTextField(
                label: l10n.fieldPassword,
                icon: AppIcons.password,
                controller: _password,
                validator: (value) =>
                    (value ?? '').isEmpty ? l10n.errorPasswordEmpty : null,
                isPassword: true,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.password],
                onSubmitted: (_) => sendByKeyboard(_logIn),
              ),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: AppButton(
                  label: l10n.forgotPassword,
                  style: AppButtonStyle.text,
                  onPressed: () {
                    context.push(AppRoutes.resetPassword);
                    return null;
                  },
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              AppButton(
                label: l10n.logInAction,
                loading: sentByKeyboard,
                onPressed: _logIn,
              ),
              SocialSignIn(submit: submit),
            ],
          ),
        ),
      ),
    ],
  );
}
