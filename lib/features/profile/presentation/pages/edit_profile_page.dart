import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/gradient_button.dart';
import '../../../../core/widgets/ui_helpers.dart';
import '../../../../injection_container.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../domain/usecases/profile_usecases.dart';

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final _form = GlobalKey<FormState>();
  late final _first = TextEditingController(text: context.read<AuthCubit>().state.user?.firstName);
  late final _last = TextEditingController(text: context.read<AuthCubit>().state.user?.lastName);
  late final _bio = TextEditingController(text: context.read<AuthCubit>().state.user?.bio);
  bool _saving = false;

  @override
  void dispose() {
    _first.dispose();
    _last.dispose();
    _bio.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final auth = context.read<AuthCubit>();
    final me = auth.state.user!;
    setState(() => _saving = true);
    final r = await sl<UpdateProfile>()(UpdateProfileParams(
      uid: me.uid,
      bio: _bio.text,
      firstName: _first.text,
      lastName: _last.text,
    ));
    if (!mounted) return;
    setState(() => _saving = false);
    r.fold(
      (f) => showSnack(context, failureText(context, f)),
      (_) {
        auth.updateUser(me.copyWith(
          bio: _bio.text.trim(),
          firstName: _first.text.trim(),
          lastName: _last.text.trim(),
        ));
        showSnack(context, context.tr('saved'));
        context.pop(true);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    String? required(String? v) =>
        (v ?? '').trim().isEmpty ? context.tr('err_required') : null;

    return AppScaffold(
      title: context.tr('edit_profile'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppTextField(
                controller: _first,
                label: context.tr('first_name'),
                maxLength: 40,
                validator: required,
              ),
              const SizedBox(height: 16),
              AppTextField(
                controller: _last,
                label: context.tr('last_name'),
                maxLength: 40,
                validator: required,
              ),
              const SizedBox(height: 16),
              AppTextField(
                controller: _bio,
                label: context.tr('bio'),
                maxLength: AppConfig.bioMax,
                minLines: 3,
                maxLines: 5,
              ),
              const SizedBox(height: 24),
              GradientButton(
                label: context.tr('save'),
                loading: _saving,
                onPressed: _save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
