import 'package:flutter/material.dart';

class ImplicitDemo extends StatefulWidget {
  const ImplicitDemo({super.key});

  @override
  State<ImplicitDemo> createState() => _ImplicitDemoState();
}

class _ImplicitDemoState extends State<ImplicitDemo> {
  bool _big = false;
  int _count = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Implicit animations')),
      body: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 600),
                curve: Curves.easeInOut,
                width: _big ? 220 : 100,
                height: _big ? 220 : 100,
                decoration: BoxDecoration(
                  color: _big ? Colors.teal : Colors.orange,
                  borderRadius: BorderRadius.circular(_big ? 48 : 8),
                ),
              ),
              const SizedBox(height: 16),
              AnimatedOpacity(
                opacity: _big ? 1.0 : 0.2,
                duration: const Duration(milliseconds: 400),
                child: const Text('Hello, motion!'),
              ),
              // T4: more implicit widgets driven by the same flag
              AnimatedPadding(
                padding: EdgeInsets.all(_big ? 16 : 4),
                duration: const Duration(milliseconds: 400),
                child: AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 400),
                  style: TextStyle(
                    fontSize: _big ? 22 : 14,
                    color: _big ? Colors.teal : Colors.grey,
                  ),
                  child: const Text('Animated text style'),
                ),
              ),
              SizedBox(
                width: 220,
                height: 40,
                child: AnimatedAlign(
                  alignment: _big ? Alignment.centerRight : Alignment.centerLeft,
                  duration: const Duration(milliseconds: 600),
                  curve: Curves.easeOutBack,
                  child: const Icon(Icons.circle, size: 24),
                ),
              ),
              // T5: counter with AnimatedSwitcher
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                transitionBuilder: (child, animation) => FadeTransition(
                  opacity: animation,
                  child: ScaleTransition(scale: animation, child: child),
                ),
                child: Text(
                  '$_count',
                  key: ValueKey(_count),
                  style: const TextStyle(fontSize: 32),
                ),
              ),
              TextButton(
                onPressed: () => setState(() => _count++),
                child: const Text('+1'),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => setState(() => _big = !_big),
        child: const Icon(Icons.play_arrow),
      ),
    );
  }
}
