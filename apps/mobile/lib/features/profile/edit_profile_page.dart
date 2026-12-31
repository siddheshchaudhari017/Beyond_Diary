import 'package:beyond_diary/core/design/app_icons.dart';
import 'package:beyond_diary/core/design/app_tokens.dart';
import 'package:beyond_diary/core/design/components/app_button.dart';
import 'package:beyond_diary/core/design/components/app_images.dart';
import 'package:beyond_diary/core/design/components/app_notice.dart';
import 'package:beyond_diary/core/design/components/app_page.dart';
import 'package:beyond_diary/core/design/components/app_text_field.dart';
import 'package:beyond_diary/core/network/api_client.dart';
import 'package:beyond_diary/features/auth/presentation/auth_form.dart';
import 'package:beyond_diary/features/profile/profile.dart';
import 'package:beyond_diary/features/profile/profile_view.dart';
import 'package:beyond_diary/l10n/app_localizations.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Not drawn on the boards. Photos join it with media upload in Sprint 6.
class EditProfilePage extends StatelessWidget {
  const EditProfilePage({super.key});

  @override
  Widget build(BuildContext context) => AppPage(
    title: AppLocalizations.of(context).editProfile,
    children: [ProfileView(builder: (_, profile) => _EditForm(profile))],
  );
}

class _EditForm extends ConsumerStatefulWidget {
  const _EditForm(this.profile);

  final Profile profile;

  @override
  ConsumerState<_EditForm> createState() => _EditFormState();
}

class _EditFormState extends ConsumerState<_EditForm>
    with AuthFormState<_EditForm> {
  late final _name = TextEditingController(text: widget.profile.name);
  late final _tagline = TextEditingController(text: widget.profile.tagline);

  @override
  void dispose() {
    _name.dispose();
    _tagline.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final saved = await submit(
      () => ref.read(apiClientProvider).patch('me', {
        'displayName': _name.text.trim(),
        'tagline': _tagline.text.trim(),
      }),
    );
    if (!saved || !mounted) return;
    ref.invalidate(profileProvider);
    showAppMessage(context, l10n.profileSaved);
    context.pop();
  }

  @override
  Widget build(BuildContext context) => Form(
    key: formKey,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(child: AppAvatar(name: widget.profile.name, size: 88)),
        const SizedBox(height: AppSpacing.xl),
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
          label: l10n.fieldTagline,
          hint: l10n.taglineHint,
          icon: AppIcons.edit,
          controller: _tagline,
          textInputAction: TextInputAction.done,
          inputFormatters: [LengthLimitingTextInputFormatter(80)],
          onSubmitted: (_) => sendByKeyboard(_save),
        ),
        const SizedBox(height: AppSpacing.xl),
        AppButton(
          label: l10n.saveChanges,
          loading: sentByKeyboard,
          onPressed: _save,
        ),
      ],
    ),
  );
}
