import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/constants/poem_topics.dart';
import '../../../../core/l10n/app_language.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/utils/color_x.dart';
import '../../../../core/utils/content_filter.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/gradient_button.dart';
import '../../../../core/widgets/language_picker.dart';
import '../../../../core/widgets/ui_helpers.dart';
import '../../../../injection_container.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../settings/presentation/cubit/settings_cubit.dart';
import '../../domain/entities/poem.dart';
import '../../domain/usecases/poem_usecases.dart';

class WritePoemPage extends StatefulWidget {
  const WritePoemPage({super.key});

  @override
  State<WritePoemPage> createState() => _WritePoemPageState();
}

class _WritePoemPageState extends State<WritePoemPage> {
  final _form = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _content = TextEditingController();
  String _topic = poemTopics.first;
  late String _lang = context.read<SettingsCubit>().state.languageCode;
  bool _saving = false;

  @override
  void dispose() {
    _title.dispose();
    _content.dispose();
    super.dispose();
  }

  Future<void> _publish() async {
    if (!_form.currentState!.validate()) return;
    final user = context.read<AuthCubit>().state.user;
    if (user == null) return;

    setState(() => _saving = true);
    final r = await sl<CreatePoem>()(NewPoem(
      authorId: user.uid,
      authorNickname: user.nickname,
      title: _title.text,
      content: _content.text,
      topic: _topic,
      language: _lang,
    ));
    if (!mounted) return;
    setState(() => _saving = false);
    r.fold(
      (f) => showSnack(context, failureText(context, f)),
      (_) {
        showSnack(context, context.tr('published'));
        context.pop(true);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final lang = languageByCode(_lang);

    return AppScaffold(
      title: context.tr('write_poem'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        child: Form(
          key: _form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // "Sadece şiir" uyarısı
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: p.accent3.o(0.18),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: p.accent3, width: 1.5),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.info_rounded, color: p.isDark ? p.accent3 : p.text),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            context.tr('guidelines_title'),
                            style: const TextStyle(fontWeight: FontWeight.w900),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            context.tr('guidelines_body'),
                            style: const TextStyle(fontSize: 13, height: 1.4),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              AppTextField(
                controller: _title,
                label: context.tr('poem_title'),
                maxLength: AppConfig.poemTitleMax,
                textInputAction: TextInputAction.next,
                validator: (v) {
                  final t = (v ?? '').trim();
                  if (t.isEmpty) return context.tr('err_required');
                  if (Validators.hasLink(t)) return context.tr('err_links');
                  if (ContentFilter.isInappropriate(t)) return context.tr('err_inappropriate');
                  return null;
                },
              ),
              const SizedBox(height: 16),
              AppTextField(
                controller: _content,
                label: context.tr('poem_content'),
                maxLength: AppConfig.poemContentMax,
                minLines: 8,
                maxLines: 16,
                keyboardType: TextInputType.multiline,
                validator: (v) {
                  final t = (v ?? '').trim();
                  if (t.isEmpty) return context.tr('err_required');
                  if (Validators.hasLink(t)) return context.tr('err_links');
                  if (ContentFilter.isInappropriate(t)) return context.tr('err_inappropriate');
                  return null;
                },
              ),
              const SizedBox(height: 8),
              Text(context.tr('poem_topic'), style: const TextStyle(fontWeight: FontWeight.w800)),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final t in poemTopics)
                    ChoiceChip(
                      label: Text(context.tr('topic_$t')),
                      selected: _topic == t,
                      selectedColor: p.accent2,
                      labelStyle: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: _topic == t ? p.onAccent : p.text,
                      ),
                      onSelected: (_) => setState(() => _topic = t),
                    ),
                ],
              ),
              const SizedBox(height: 20),
              Text(context.tr('poem_language'), style: const TextStyle(fontWeight: FontWeight.w800)),
              const SizedBox(height: 10),
              InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () async {
                  final pick = await showLanguagePicker(context, selected: _lang);
                  if (pick?.code != null) setState(() => _lang = pick!.code!);
                },
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: p.card,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: p.border, width: 1.5),
                  ),
                  child: Row(
                    children: [
                      Text(lang.flag, style: const TextStyle(fontSize: 22)),
                      const SizedBox(width: 12),
                      Text(lang.nativeName, style: const TextStyle(fontWeight: FontWeight.w700)),
                      const Spacer(),
                      const Icon(Icons.expand_more_rounded),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 28),
              GradientButton(
                label: context.tr('publish'),
                icon: Icons.send_rounded,
                loading: _saving,
                onPressed: _publish,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
