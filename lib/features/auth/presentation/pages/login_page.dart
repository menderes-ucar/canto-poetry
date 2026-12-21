import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/gradient_button.dart';
import '../../../../core/widgets/ui_helpers.dart';
import '../../../settings/presentation/widgets/theme_picker.dart';
import '../cubit/auth_cubit.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_form.currentState!.validate()) return;
    context.read<AuthCubit>().login(_email.text, _password.text);
  }

  Future<void> _forgot() async {
    final controller = TextEditingController(text: _email.text);
    final email = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(ctx.tr('forgot_password')),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.emailAddress,
          decoration: InputDecoration(labelText: ctx.tr('email')),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(ctx.tr('cancel')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, controller.text.trim()),
            child: Text(ctx.tr('confirm')),
          ),
        ],
      ),
    );
    controller.dispose();
    if (email == null || !mounted) return;
    if (!Validators.isEmail(email)) {
      showSnack(context, context.tr('err_email'));
      return;
    }
    context.read<AuthCubit>().sendPasswordReset(email);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return BlocListener<AuthCubit, AuthState>(
      listenWhen: (a, b) => a.failure != b.failure || a.resetSent != b.resetSent,
      listener: (context, state) {
        if (state.failure != null) {
          showSnack(context, failureText(context, state.failure!));
          context.read<AuthCubit>().clearMessages();
        } else if (state.resetSent) {
          showSnack(context, context.tr('reset_sent'));
          context.read<AuthCubit>().clearMessages();
        }
      },
      child: AppScaffold(
        body: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
          child: Form(
            key: _form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const PreferencesBar(),
                const SizedBox(height: 28),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: IconButton(
                    onPressed: () => context.pop(),
                    icon: const Icon(Icons.arrow_back_rounded),
                  ),
                ),
                Text(
                  context.tr('login'),
                  style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 24),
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
                  autofillHints: const [AutofillHints.password],
                  onSubmitted: (_) => _submit(),
                  validator: (v) =>
                      (v ?? '').isEmpty ? context.tr('err_required') : null,
                ),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: TextButton(
                    onPressed: _forgot,
                    child: Text(
                      context.tr('forgot_password'),
                      style: TextStyle(color: p.accent, fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                BlocBuilder<AuthCubit, AuthState>(
                  buildWhen: (a, b) => a.submitting != b.submitting,
                  builder: (context, state) => GradientButton(
                    label: context.tr('login'),
                    loading: state.submitting,
                    onPressed: _submit,
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Flexible(
                      child: Text(
                        context.tr('no_account'),
                        style: TextStyle(color: p.textMuted),
                      ),
                    ),
                    TextButton(
                      onPressed: () => context.pushReplacement('/register'),
                      child: Text(
                        context.tr('register'),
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
