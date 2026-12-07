import 'package:flutter/material.dart';

import '../../../core/l10n/l10n_context.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_app_bar.dart';
import '../../../core/widgets/app_scaffold.dart';
import '../domain/character_mood.dart';
import 'character_view.dart';
import 'teacher_speech_service.dart';

class CharacterPlaygroundPage extends StatefulWidget {
  const CharacterPlaygroundPage({super.key});

  @override
  State<CharacterPlaygroundPage> createState() => _CharacterPlaygroundPageState();
}

class _CharacterPlaygroundPageState extends State<CharacterPlaygroundPage> {
  final CharacterController _controller = CharacterController();
  late final TeacherSpeechService _speech;
  CharacterMood _mood = CharacterMood.calm;

  @override
  void initState() {
    super.initState();
    _speech = TeacherSpeechService();
  }

  @override
  void dispose() {
    _speech.dispose();
    super.dispose();
  }

  Future<void> _say(TeacherPhrase phrase) async {
    _controller.talk();
    await _speech.speak(phrase);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppScaffold(
      appBar: AppAppBar(title: l10n.characterPlayground),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CharacterView(controller: _controller, mood: _mood, size: 280),
              const SizedBox(height: AppSpacing.lg),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                alignment: WrapAlignment.center,
                children: [
                  ChoiceChip(
                    label: Text(l10n.characterMoodCalm),
                    selected: _mood == CharacterMood.calm,
                    onSelected: (_) => setState(() => _mood = CharacterMood.calm),
                  ),
                  ChoiceChip(
                    label: Text(l10n.characterMoodAlert),
                    selected: _mood == CharacterMood.alert,
                    onSelected: (_) => setState(() => _mood = CharacterMood.alert),
                  ),
                  ChoiceChip(
                    label: Text(l10n.characterMoodHappy),
                    selected: _mood == CharacterMood.happy,
                    onSelected: (_) => setState(() => _mood = CharacterMood.happy),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                alignment: WrapAlignment.center,
                children: [
                  FilledButton.tonal(onPressed: _controller.blink, child: Text(l10n.characterBlink)),
                  FilledButton.tonal(onPressed: _controller.react, child: Text(l10n.characterReact)),
                  FilledButton.tonal(onPressed: () { _controller.talk(); }, child: const Text('Talk')),
                  FilledButton.tonal(onPressed: _controller.celebrate, child: const Text('Celebrate')),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                alignment: WrapAlignment.center,
                children: [
                  for (final p in TeacherPhrase.values)
                    ActionChip(
                      label: Text(p.name),
                      onPressed: () => _say(p),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
