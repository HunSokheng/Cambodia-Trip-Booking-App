import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/localization/l10n.dart';
import '../../../app/theme/app_tokens.dart';
import '../../../core/validators/validators.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../shared/widgets/common.dart';
import '../domain/user_profile.dart';
import 'profile_providers.dart';

/// Edit the traveller profile stored (encrypted) on this device.
class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final UserProfile _initial =
      ref.read(profileProvider).value ?? const UserProfile();
  late final _name = TextEditingController(text: _initial.fullName);
  late final _email = TextEditingController(text: _initial.email);
  late final _phone = TextEditingController(text: _initial.phone);
  late final _country = TextEditingController(text: _initial.homeCountry);
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _country.dispose();
    super.dispose();
  }

  /// Fields are optional in the profile, but must be valid if filled in.
  FormFieldValidator<String> _optional(
    ValidationError? Function(String?) validate,
  ) => (v) {
    if (v?.trim().isEmpty ?? true) return null;
    final error = validate(v);
    return error == null ? null : context.formats.validation(error);
  };

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);
    final messenger = ScaffoldMessenger.of(context);
    final saved = context.l10n.profileSaved;
    try {
      await ref
          .read(profileProvider.notifier)
          .save(
            _initial.copyWith(
              fullName: Validators.sanitize(_name.text),
              email: _email.text.trim(),
              phone: _phone.text.trim(),
              homeCountry: Validators.sanitize(_country.text),
            ),
          );
    } on Object catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      messenger.showSnackBar(SnackBar(content: Text(context.formats.error(e))));
      return;
    }
    if (!mounted) return;
    messenger.showSnackBar(SnackBar(content: Text(saved)));
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.personalDetails)),
      body: Form(
        key: _formKey,
        child: AutofillGroup(
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.page),
            children: [
              NoticeBanner(
                icon: Icons.lock_outline,
                message: l10n.privacyNotice,
              ),
              const SizedBox(height: AppSpacing.xl),
              AppTextField(
                controller: _name,
                label: l10n.fullName,
                prefixIcon: Icons.person_outline,
                textCapitalization: TextCapitalization.words,
                autofillHints: const [AutofillHints.name],
                inputFormatters: [
                  LengthLimitingTextInputFormatter(Validators.nameMaxLength),
                ],
                validator: _optional(Validators.requiredName),
              ),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                controller: _email,
                label: l10n.email,
                prefixIcon: Icons.mail_outline,
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email],
                validator: _optional(Validators.email),
              ),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                controller: _phone,
                label: l10n.phone,
                hint: l10n.phoneHint,
                prefixIcon: Icons.phone_outlined,
                keyboardType: TextInputType.phone,
                autofillHints: const [AutofillHints.telephoneNumber],
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9+\-\s()]')),
                  LengthLimitingTextInputFormatter(20),
                ],
                validator: _optional(Validators.phone),
              ),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                controller: _country,
                label: l10n.homeCountry,
                prefixIcon: Icons.public,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.countryName],
                inputFormatters: [LengthLimitingTextInputFormatter(56)],
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomActionBar(
        child: AppButton(
          label: l10n.save,
          loading: _saving,
          expand: true,
          onPressed: _save,
        ),
      ),
    );
  }
}
