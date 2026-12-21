import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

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
  final _picker = ImagePicker();
  final List<String> _images = [];
  bool _picking = false;

  @override
  void dispose() {
    _title.dispose();
    _content.dispose();
    super.dispose();
  }

  Future<void> _pickImages() async {
    final left = AppConfig.poemImagesMax - _images.length;
    if (_picking || left <= 0) return;
    _picking = true;
    try {
      final List<XFile> picked;
      if (left == 1) {
        // pickMultiImage en az 2'lik sınır ister.
        final one = await _picker.pickImage(
          source: ImageSource.gallery,
          maxWidth: 1600,
          imageQuality: 80,
          requestFullMetadata: false,
        );
        picked = [if (one != null) one];
      } else {
        picked = await _picker.pickMultiImage(
          limit: left,
          maxWidth: 1600,
          imageQuality: 80,
          requestFullMetadata: false,
        );
      }
      if (!mounted) return;
      if (picked.length > left) showSnack(context, context.tr('images_limit'));
      setState(() => _images.addAll(picked.take(left).map((x) => x.path)));
    } catch (_) {
      if (mounted) showSnack(context, context.tr('err_generic'));
    } finally {
      _picking = false;
    }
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
      imagePaths: List.of(_images),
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
                  if (t.isEmpty) {
                    return _images.isEmpty ? context.tr('err_poem_empty') : null;
                  }
                  if (Validators.hasLink(t)) return context.tr('err_links');
                  if (ContentFilter.isInappropriate(t)) return context.tr('err_inappropriate');
                  return null;
                },
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: _saving || _images.length >= AppConfig.poemImagesMax
                    ? null
                    : _pickImages,
                icon: const Icon(Icons.add_photo_alternate_rounded),
                label: Text(
                  '${context.tr('add_images')} (${_images.length}/${AppConfig.poemImagesMax})',
                ),
              ),
              if (_images.isNotEmpty) ...[
                const SizedBox(height: 10),
                SizedBox(
                  height: 96,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _images.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (context, i) => Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: Image.file(
                            File(_images[i]),
                            width: 96,
                            height: 96,
                            fit: BoxFit.cover,
                          ),
                        ),
                        PositionedDirectional(
                          top: 4,
                          end: 4,
                          child: GestureDetector(
                            onTap: _saving
                                ? null
                                : () => setState(() => _images.removeAt(i)),
                            child: const CircleAvatar(
                              radius: 13,
                              backgroundColor: Colors.black54,
                              child: Icon(Icons.close_rounded,
                                  size: 16, color: Colors.white),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 16),
              Text(context.tr('poem_topic'), style: const TextStyle(fontWeight: FontWeight.w800)),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                initialValue: _topic,
                isExpanded: true,
                menuMaxHeight: 360,
                borderRadius: BorderRadius.circular(16),
                items: [
                  for (final t in poemTopics)
                    DropdownMenuItem(value: t, child: Text(context.tr('topic_$t'))),
                ],
                onChanged: (t) {
                  if (t != null) setState(() => _topic = t);
                },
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
