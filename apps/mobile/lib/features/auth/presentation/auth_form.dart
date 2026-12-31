import 'dart:math';

import 'package:beyond_diary/core/design/app_art.dart';
import 'package:beyond_diary/core/design/app_colors.dart';
import 'package:beyond_diary/core/design/app_icons.dart';
import 'package:beyond_diary/core/design/app_tokens.dart';
import 'package:beyond_diary/core/design/components/app_button.dart';
import 'package:beyond_diary/core/design/components/app_notice.dart';
import 'package:beyond_diary/core/design/components/app_text_field.dart';
import 'package:beyond_diary/core/network/api_exception.dart';
import 'package:beyond_diary/features/auth/application/auth_controller.dart';
import 'package:beyond_diary/features/auth/data/auth_repository.dart';
import 'package:beyond_diary/l10n/app_localizations.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Shared behaviour of the sign-in forms: checking fields, sending once and
/// showing what went wrong.
mixin AuthFormState<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  final formKey = GlobalKey<FormState>();
  String? formError;
  bool _busy = false;

  /// True while a form sent with the keyboard is working. The main button
  /// shows it.
  bool sentByKeyboard = false;

  AppLocalizations get l10n => AppLocalizations.of(context);

  /// Returns true only when [work] finished. [messages] explains the error
  /// codes this form expects.
  Future<bool> submit(
    Future<void> Function() work, {
    Map<String, String> messages = const {},
    bool validate = true,
  }) async {
    // The keyboard's "done" key can start this as well as the button.
    if (_busy) return false;
    if (validate && !formKey.currentState!.validate()) return false;
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => formError = null);
    _busy = true;
    try {
      await work();
      return true;
    } on Exception catch (error) {
      if (mounted) setState(() => formError = _explain(error, messages));
      return false;
    } finally {
      _busy = false;
    }
  }

  Future<void> sendByKeyboard(Future<void> Function() send) async {
    if (_busy) return;
    setState(() => sentByKeyboard = true);
    await send();
    if (mounted) setState(() => sentByKeyboard = false);
  }

  String _explain(Exception error, Map<String, String> messages) {
    // Not from the server: for example, secure storage is unavailable.
    if (error is! ApiException) return l10n.errorUnknown;
    // The server checks addresses more strictly than this form.
    if (error.fields.contains('email')) return l10n.errorEmail;
    return messages[error.code] ??
        switch (error.code) {
          ApiException.offline => l10n.errorOffline,
          ApiException.rateLimited => l10n.errorTooMany,
          _ => l10n.errorUnknown,
        };
  }

  String? checkEmail(String? value) =>
      RegExp(r'^\S+@\S+\.\S+$').hasMatch(value?.trim() ?? '')
      ? null
      : l10n.errorEmail;

  /// The same limits as the server.
  String? checkNewPassword(String? value) => switch ((value ?? '').length) {
    < 8 => l10n.errorPasswordShort,
    > 128 => l10n.errorPasswordLong,
    _ => null,
  };

  String? checkCode(String? value) =>
      (value ?? '').length == 6 ? null : l10n.errorCode;
}

/// Centred title, subtitle and round picture, as on board screen 2.
class AuthHeading extends StatelessWidget {
  const AuthHeading({
    required this.title,
    required this.body,
    this.art = AppArt.boyCelebrating,
    super.key,
  });

  final String title;
  final String body;
  final AppArt art;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
    child: Column(
      children: [
        Semantics(
          header: true,
          child: Text(
            title,
            style: context.text.headlineMedium,
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          body,
          style: context.text.bodyLarge?.copyWith(
            color: context.colors.textSecondary,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppSpacing.lg),
        Container(
          width: 112,
          height: 112,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: context.colors.levelSurface,
          ),
          foregroundDecoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: context.colors.brandText, width: 1.5),
          ),
          padding: const EdgeInsets.only(top: AppSpacing.sm),
          child: AppArtwork(
            art,
            fit: BoxFit.cover,
            alignment: Alignment.topCenter,
          ),
        ),
      ],
    ),
  );
}

class FormErrorSlot extends StatelessWidget {
  const FormErrorSlot(this.message, {super.key});

  final String? message;

  @override
  Widget build(BuildContext context) => message == null
      ? const SizedBox.shrink()
      : Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.lg),
          child: AppErrorNotice(message!),
        );
}

class CodeField extends StatelessWidget {
  const CodeField({
    required this.controller,
    required this.validator,
    this.onSubmitted,
    super.key,
  });

  final TextEditingController controller;
  final FormFieldValidator<String> validator;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) => AppTextField(
    label: AppLocalizations.of(context).fieldCode,
    icon: AppIcons.code,
    controller: controller,
    validator: validator,
    keyboardType: TextInputType.number,
    autofillHints: const [AutofillHints.oneTimeCode],
    inputFormatters: [
      FilteringTextInputFormatter.digitsOnly,
      LengthLimitingTextInputFormatter(6),
    ],
    onSubmitted: onSubmitted,
  );
}

/// A question followed by a link, such as "New here? Sign up".
class AuthSwitch extends StatelessWidget {
  const AuthSwitch({
    required this.question,
    required this.action,
    required this.onTap,
    super.key,
  });

  final String question;
  final String action;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.center,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      Text(question, style: context.text.bodyMedium),
      AppButton(
        label: action,
        style: AppButtonStyle.text,
        onPressed: () {
          onTap();
          return null;
        },
      ),
    ],
  );
}

/// Google and Apple. Shown only in development, where they open the server's
/// test accounts, until the real sign-in exists.
class SocialSignIn extends ConsumerWidget {
  const SocialSignIn({required this.submit, super.key});

  final Future<bool> Function(
    Future<void> Function() work, {
    Map<String, String> messages,
    bool validate,
  })
  submit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (kReleaseMode) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    Widget button(String label, Widget logo, SocialAccount account) =>
        _RoundButton(
          label: label,
          onPressed: () => submit(
            () => ref
                .read(authControllerProvider.notifier)
                .signInWithTestAccount(account),
            messages: {ApiException.conflict: l10n.errorEmailOtherMethod},
            validate: false,
          ),
          child: logo,
        );
    return Column(
      children: [
        const SizedBox(height: AppSpacing.xl),
        Text(l10n.continueWith, style: context.text.bodyMedium),
        const SizedBox(height: AppSpacing.md),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            button(
              l10n.socialGoogle,
              const CustomPaint(size: Size.square(22), painter: _GoogleLogo()),
              SocialAccount.google,
            ),
            const SizedBox(width: AppSpacing.lg),
            button(
              l10n.socialApple,
              Icon(AppIcons.apple, size: 28, color: context.colors.textPrimary),
              SocialAccount.apple,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          l10n.socialTestNote,
          style: context.text.bodySmall,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _RoundButton extends StatefulWidget {
  const _RoundButton({
    required this.label,
    required this.onPressed,
    required this.child,
  });

  final String label;
  final Future<void> Function() onPressed;
  final Widget child;

  @override
  State<_RoundButton> createState() => _RoundButtonState();
}

class _RoundButtonState extends State<_RoundButton> {
  bool _pending = false;

  Future<void> _press() async {
    setState(() => _pending = true);
    await widget.onPressed();
    if (mounted) setState(() => _pending = false);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Tooltip(
      message: widget.label,
      child: Semantics(
        button: true,
        enabled: !_pending,
        child: Material(
          color: c.surface,
          shape: CircleBorder(side: BorderSide(color: c.controlBorder)),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: _pending ? null : _press,
            child: SizedBox.square(
              dimension: AppSizes.button,
              child: Center(
                child: _pending
                    ? SizedBox.square(
                        dimension: AppSizes.iconSmall,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: c.brandText,
                        ),
                      )
                    : widget.child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _GoogleLogo extends CustomPainter {
  const _GoogleLogo();

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = size.width * 0.2;
    final ring = (Offset.zero & size).deflate(stroke / 2);
    void arc(Color color, double from, double to) => canvas.drawArc(
      ring,
      from * pi / 180,
      (to - from) * pi / 180,
      false,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke,
    );
    arc(GoogleColors.green, 45, 150);
    arc(GoogleColors.yellow, 148, 212);
    arc(GoogleColors.red, 210, 318);
    arc(GoogleColors.blue, 0, 47);
    canvas.drawRect(
      Rect.fromLTRB(
        size.width / 2,
        size.height / 2 - stroke / 2,
        size.width * 0.985,
        size.height / 2 + stroke / 2,
      ),
      Paint()..color = GoogleColors.blue,
    );
  }

  @override
  bool shouldRepaint(_GoogleLogo oldDelegate) => false;
}
