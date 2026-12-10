import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';

class PhysicsDemo extends StatefulWidget {
  const PhysicsDemo({super.key});

  @override
  State<PhysicsDemo> createState() => _PhysicsDemoState();
}

class _PhysicsDemoState extends State<PhysicsDemo> with TickerProviderStateMixin {
  late final AnimationController _controller = AnimationController.unbounded(vsync: this);
  late final AnimationController _drop = AnimationController(vsync: this); // T10, bounded 0..1
  Alignment _dragAlignment = Alignment.center;
  Animation<Alignment> _animation = const AlwaysStoppedAnimation(Alignment.center);
  bool _bounced = false;

  static const _spring = SpringDescription(mass: 1, stiffness: 180, damping: 12);

  @override
  void initState() {
    super.initState();
    _controller.addListener(() => setState(() => _dragAlignment = _animation.value));
    _drop.addStatusListener((status) {
      if (status == AnimationStatus.completed && !_bounced) {
        _bounced = true;
        _drop.animateWith(SpringSimulation(_spring, 1, 1, -3)); // short bounce up and back
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _drop.dispose();
    super.dispose();
  }

  void _runSpring(Offset pixelsPerSecond, Size size) {
    _animation = _controller.drive(AlignmentTween(begin: _dragAlignment, end: Alignment.center));
    final velocity = Offset(pixelsPerSecond.dx / size.width, pixelsPerSecond.dy / size.height).distance;
    _controller.animateWith(SpringSimulation(_spring, 0, 1, -velocity));
  }

  void _dropBall() {
    _bounced = false;
    _drop.value = 0;
    _drop.animateWith(GravitySimulation(2.0, 0, 1, 0));
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Physics: spring and gravity')),
      body: Stack(
        children: [
          GestureDetector(
            onPanDown: (_) => _controller.stop(),
            onPanUpdate: (details) => setState(() {
              _dragAlignment += Alignment(
                details.delta.dx / (size.width / 2),
                details.delta.dy / (size.height / 2),
              );
            }),
            onPanEnd: (details) => _runSpring(details.velocity.pixelsPerSecond, size),
            child: Align(
              alignment: _dragAlignment,
              child: const Card(child: Padding(padding: EdgeInsets.all(24), child: FlutterLogo(size: 96))),
            ),
          ),
          AnimatedBuilder(
            animation: _drop,
            builder: (context, child) =>
                Align(alignment: Alignment(0.85, -1 + 2 * _drop.value), child: child),
            child: const CircleAvatar(radius: 20, backgroundColor: Colors.deepOrange),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _dropBall,
        label: const Text('Drop'),
        icon: const Icon(Icons.arrow_downward),
      ),
    );
  }
}
