import 'package:beyond_diary/app/router.dart';
import 'package:beyond_diary/core/design/app_icons.dart';
import 'package:beyond_diary/core/design/app_tokens.dart';
import 'package:beyond_diary/core/design/components/app_button.dart';
import 'package:beyond_diary/core/design/components/app_page.dart';
import 'package:beyond_diary/core/design/components/app_text_field.dart';
import 'package:beyond_diary/core/network/api_exception.dart';
import 'package:beyond_diary/features/auth/application/auth_controller.dart';
import 'package:beyond_diary/features/auth/presentation/auth_form.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Board screen 2.
class SignUpPage extends ConsumerStatefulWidget {
  const SignUpPage({super.key});

  @override
  ConsumerState<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends ConsumerState<SignUpPage>
    with AuthFormState<SignUpPage> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  // The router opens the next page once the account exists.
  Future<void> _signUp() => submit(
    () => ref
        .read(authControllerProvider.notifier)
        .register(
          name: _name.text.trim(),
          email: _email.text.trim(),
          password: _password.text,
        ),
    messages: {ApiException.conflict: l10n.errorEmailTaken},
  );

  @override
  Widget build(BuildContext context) => AppPage(
    children: [
      Form(
        key: formKey,
        child: AutofillGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AuthHeading(title: l10n.signUpTitle, body: l10n.signUpSubtitle),
              FormErrorSlot(formError),
              AppTextField(
                label: l10n.fieldName,
                icon: AppIcons.person,
                controller: _name,
                validator: (value) =>
                    (value ?? '').trim().isEmpty ? l10n.errorName : null,
                keyboardType: TextInputType.name,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.name],
                inputFormatters: [LengthLimitingTextInputFormatter(80)],
              ),
              const SizedBox(height: AppSpacing.lg),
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
                label: l10n.fieldNewPassword,
                hint: l10n.passwordHint,
                icon: AppIcons.password,
                controller: _password,
                validator: checkNewPassword,
                isPassword: true,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.newPassword],
                onSubmitted: (_) => sendByKeyboard(_signUp),
              ),
              const SizedBox(height: AppSpacing.xl),
              AppButton(
                label: l10n.signUpAction,
                loading: sentByKeyboard,
                onPressed: _signUp,
              ),
              SocialSignIn(submit: submit),
              const SizedBox(height: AppSpacing.lg),
              AuthSwitch(
                question: l10n.haveAccount,
                action: l10n.logInAction,
                onTap: () => context.go(AppRoutes.logIn),
              ),
            ],
          ),
        ),
      ),
    ],
  );
}
