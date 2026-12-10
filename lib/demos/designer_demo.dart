import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:rive/rive.dart';

class DesignerDemo extends StatefulWidget {
  const DesignerDemo({super.key});

  @override
  State<DesignerDemo> createState() => _DesignerDemoState();
}

class _DesignerDemoState extends State<DesignerDemo> with SingleTickerProviderStateMixin {
  late final AnimationController _lottie = AnimationController(vsync: this);
  StateMachineController? _rive;
  SMITrigger? _bump;
  bool _liked = false;

  @override
  void dispose() {
    _lottie.dispose();
    _rive?.dispose();
    super.dispose();
  }

  // T18: first tap plays forward, second tap plays in reverse.
  void _toggleLike() {
    _liked ? _lottie.reverse() : _lottie.forward();
    setState(() => _liked = !_liked);
  }

  // T19: attach the state machine and find its trigger input.
  void _onRiveInit(Artboard artboard) {
    final controller = StateMachineController.fromArtboard(artboard, 'bumpy');
    if (controller == null) return;
    artboard.addController(controller);
    _rive = controller;
    _bump = controller.findInput<bool>('bump') as SMITrigger?;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Lottie and Rive')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Lottie: tap the heart to like / unlike'),
          GestureDetector(
            onTap: _toggleLike,
            child: Lottie.asset(
              'assets/lottie/like.json',
              controller: _lottie,
              height: 200,
              onLoaded: (composition) => _lottie.duration = composition.duration,
            ),
          ),
          const SizedBox(height: 24),
          const Text('Rive: a .riv file with its own state machine'),
          SizedBox(
            height: 240,
            child: RiveAnimation.asset(
              'assets/rive/vehicles.riv',
              fit: BoxFit.contain,
              onInit: _onRiveInit,
            ),
          ),
          FilledButton(onPressed: () => _bump?.fire(), child: const Text('Bump the car')),
        ],
      ),
    );
  }
}
