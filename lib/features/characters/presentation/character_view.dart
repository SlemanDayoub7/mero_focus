import 'package:flutter/widgets.dart';
import 'package:rive/rive.dart';

import '../domain/character_mood.dart';

class CharacterController {
  NumberInput? _mood;
  TriggerInput? _blink;
  TriggerInput? _react;
  TriggerInput? _talk;
  TriggerInput? _celebrate;
  NumberInput? _phase;

  void attach(StateMachine stateMachine) {
    // ignore: deprecated_member_use
    _mood = stateMachine.number('mood');
    // ignore: deprecated_member_use
    _blink = stateMachine.trigger('blink');
    // ignore: deprecated_member_use
    _react = stateMachine.trigger('react');
    // ignore: deprecated_member_use
    _talk = stateMachine.trigger('talk');
    // ignore: deprecated_member_use
    _celebrate = stateMachine.trigger('celebrate');
    // ignore: deprecated_member_use
    _phase = stateMachine.number('phase');
  }

  void detach() {
    _mood = null;
    _blink = null;
    _react = null;
    _talk = null;
    _celebrate = null;
    _phase = null;
  }

  void setMood(CharacterMood mood) {
    final input = _mood;
    if (input != null) input.value = mood.value;
  }

  /// 0=idle,1=focus,2=break,3=longBreak
  void setPhase(double phase) {
    final input = _phase;
    if (input != null) input.value = phase;
  }

  void blink() => _blink?.fire();
  void react() => _react?.fire();
  void talk() => _talk?.fire();
  void celebrate() => _celebrate?.fire();
}

class CharacterView extends StatefulWidget {
  const CharacterView({
    super.key,
    required this.controller,
    this.mood = CharacterMood.calm,
    this.size = 220,
  });

  final CharacterController controller;
  final CharacterMood mood;
  final double size;

  @override
  State<CharacterView> createState() => _CharacterViewState();
}

class _CharacterViewState extends State<CharacterView> {
  late final FileLoader _fileLoader;

  @override
  void initState() {
    super.initState();
    _fileLoader = FileLoader.fromAsset(
      'assets/characters/placeholder/placeholder.riv',
      riveFactory: Factory.rive,
    );
  }

  @override
  void didUpdateWidget(covariant CharacterView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.mood != widget.mood) {
      widget.controller.setMood(widget.mood);
    }
  }

  @override
  void dispose() {
    widget.controller.detach();
    _fileLoader.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: widget.size,
      child: RiveWidgetBuilder(
        fileLoader: _fileLoader,
        artboardSelector: ArtboardSelector.byName('Mascot'),
        stateMachineSelector: StateMachineSelector.byName('CharacterSM'),
        onLoaded: (state) {
          widget.controller.attach(state.controller.stateMachine);
          widget.controller.setMood(widget.mood);
        },
        builder: (context, state) {
          return switch (state) {
            RiveLoading() => const SizedBox.shrink(),
            RiveFailed() => const SizedBox.shrink(),
            RiveLoaded() => RiveWidget(
                controller: state.controller,
                fit: Fit.contain,
              ),
          };
        },
      ),
    );
  }
}
