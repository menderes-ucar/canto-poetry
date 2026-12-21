import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/gradient_button.dart';
import '../../../../core/widgets/ui_helpers.dart';
import '../../../settings/presentation/cubit/settings_cubit.dart';
import '../../../settings/presentation/widgets/theme_picker.dart';
import '../cubit/auth_cubit.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _form = GlobalKey<FormState>();
  final _nick = TextEditingController();
  final _first = TextEditingController();
  final _last = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _accepted = false;
  bool _termsError = false;

  @override
  void dispose() {
    for (final c in [_nick, _first, _last, _email, _password]) {
      c.dispose();
    }
    super.dispose();
  }

  void _submit() {
    final valid = _form.currentState!.validate();
    setState(() => _termsError = !_accepted);
    if (!valid || !_accepted) return;
    context.read<AuthCubit>().register(
          email: _email.text,
          password: _password.text,
          nickname: _nick.text,
          firstName: _first.text,
          lastName: _last.text,
          lang: context.read<SettingsCubit>().state.languageCode,
        );
  }

  Future<void> _open(String url) =>
      launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    String? required(String? v) =>
        (v ?? '').trim().isEmpty ? context.tr('err_required') : null;

    return BlocListener<AuthCubit, AuthState>(
      listenWhen: (a, b) => a.failure != b.failure,
      listener: (context, state) {
        if (state.failure != null) {
          showSnack(context, failureText(context, state.failure!));
          context.read<AuthCubit>().clearMessages();
        }
      },
      child: AppScaffold(
        body: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
          child: Form(
            key: _form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const PreferencesBar(),
                const SizedBox(height: 20),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: IconButton(
                    onPressed: () => context.pop(),
                    icon: const Icon(Icons.arrow_back_rounded),
                  ),
                ),
                Text(
                  context.tr('register'),
                  style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 24),
                AppTextField(
                  controller: _nick,
                  label: context.tr('nickname'),
                  icon: Icons.tag_rounded,
                  maxLength: 20,
                  textInputAction: TextInputAction.next,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z0-9_]')),
                  ],
                  validator: (v) =>
                      Validators.isNickname(v ?? '') ? null : context.tr('err_nickname'),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: AppTextField(
                        controller: _first,
                        label: context.tr('first_name'),
                        textInputAction: TextInputAction.next,
                        maxLength: 40,
                        autofillHints: const [AutofillHints.givenName],
                        validator: required,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: AppTextField(
                        controller: _last,
                        label: context.tr('last_name'),
                        textInputAction: TextInputAction.next,
                        maxLength: 40,
                        autofillHints: const [AutofillHints.familyName],
                        validator: required,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _email,
                  label: context.tr('email'),
                  icon: Icons.alternate_email_rounded,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.email],
                  validator: (v) =>
                      Validators.isEmail(v ?? '') ? null : context.tr('err_email'),
                ),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _password,
                  label: context.tr('password'),
                  icon: Icons.lock_rounded,
                  obscure: true,
                  textInputAction: TextInputAction.done,
                  autofillHints: const [AutofillHints.newPassword],
                  onSubmitted: (_) => _submit(),
                  validator: (v) =>
                      Validators.isPassword(v ?? '') ? null : context.tr('err_password'),
                ),
                const SizedBox(height: 12),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  value: _accepted,
                  onChanged: (v) => setState(() {
                    _accepted = v ?? false;
                    _termsError = false;
                  }),
                  title: Text(
                    context.tr('accept_terms'),
                    style: TextStyle(
                      fontSize: 13,
                      color: _termsError ? const Color(0xFFFF4D6D) : null,
                    ),
                  ),
                  subtitle: Wrap(
                    children: [
                      TextButton(
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.zero,
                          minimumSize: const Size(0, 32),
                        ),
                        onPressed: () => _open(AppConfig.termsUrl),
                        child: Text(
                          context.tr('terms'),
                          style: TextStyle(color: p.accent, fontWeight: FontWeight.w700),
                        ),
                      ),
                      const SizedBox(width: 16),
                      TextButton(
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.zero,
                          minimumSize: const Size(0, 32),
                        ),
                        onPressed: () => _open(AppConfig.privacyUrl),
                        child: Text(
                          context.tr('privacy'),
                          style: TextStyle(color: p.accent, fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                ),
                if (_termsError)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      context.tr('err_terms'),
                      style: const TextStyle(color: Color(0xFFFF4D6D), fontSize: 12),
                    ),
                  ),
                const SizedBox(height: 8),
                BlocBuilder<AuthCubit, AuthState>(
                  buildWhen: (a, b) => a.submitting != b.submitting,
                  builder: (context, state) => GradientButton(
                    label: context.tr('register'),
                    loading: state.submitting,
                    onPressed: _submit,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Flexible(
                      child: Text(
                        context.tr('have_account'),
                        style: TextStyle(color: p.textMuted),
                      ),
                    ),
                    TextButton(
                      onPressed: () => context.pushReplacement('/login'),
                      child: Text(
                        context.tr('login'),
                        style: TextStyle(color: p.accent, fontWeight: FontWeight.w800),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
