import 'package:animations/animations.dart';
import 'package:flutter/material.dart';

class PrecannedDemo extends StatefulWidget {
  const PrecannedDemo({super.key});

  @override
  State<PrecannedDemo> createState() => _PrecannedDemoState();
}

class _PrecannedDemoState extends State<PrecannedDemo> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pre-canned (Material motion)'),
        actions: [
          IconButton(
            tooltip: 'Onboarding',
            icon: const Icon(Icons.school),
            onPressed: () => Navigator.of(context)
                .push(MaterialPageRoute(builder: (_) => const OnboardingScreen())),
          ),
          IconButton(
            tooltip: 'Dialog',
            icon: const Icon(Icons.info_outline),
            onPressed: () => showModal<void>(
              context: context,
              configuration: const FadeScaleTransitionConfiguration(),
              builder: (context) => AlertDialog(
                title: const Text('Fade scale'),
                content: const Text('This dialog faded and scaled in.'),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK')),
                ],
              ),
            ),
          ),
        ],
      ),
      body: PageTransitionSwitcher(
        transitionBuilder: (child, primary, secondary) => FadeThroughTransition(
          animation: primary,
          secondaryAnimation: secondary,
          child: child,
        ),
        child: _tab == 0 ? const Inbox(key: ValueKey('inbox')) : const Starred(key: ValueKey('starred')),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.inbox), label: 'Inbox'),
          NavigationDestination(icon: Icon(Icons.star), label: 'Starred'),
        ],
      ),
    );
  }
}

class Inbox extends StatelessWidget {
  const Inbox({super.key});

  @override
  Widget build(BuildContext context) => ListView(
        children: [
          for (var i = 1; i <= 5; i++)
            OpenContainer(
              closedBuilder: (context, open) => ListTile(title: Text('Message $i'), onTap: open),
              openBuilder: (context, close) => Scaffold(
                appBar: AppBar(title: Text('Message $i')),
                body: const Center(child: Text('The tile grew into this page.')),
              ),
            ),
        ],
      );
}

class Starred extends StatelessWidget {
  const Starred({super.key});

  @override
  Widget build(BuildContext context) => const Center(child: Text('No starred messages'));
}

/// T13: three-step onboarding with a horizontal shared-axis transition.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const steps = ['Welcome to Motion Lab', 'Tap a demo to open it', 'Enjoy the motion!'];
  int _step = 0;
  bool _back = false;

  void _go(int delta) => setState(() {
        _back = delta < 0;
        _step += delta;
      });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Step ${_step + 1} of ${steps.length}')),
      body: PageTransitionSwitcher(
        reverse: _back,
        transitionBuilder: (child, primary, secondary) => SharedAxisTransition(
          animation: primary,
          secondaryAnimation: secondary,
          transitionType: SharedAxisTransitionType.horizontal,
          child: child,
        ),
        child: Center(
          key: ValueKey(_step),
          child: Text(steps[_step], style: Theme.of(context).textTheme.headlineSmall),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              TextButton(onPressed: _step > 0 ? () => _go(-1) : null, child: const Text('Back')),
              FilledButton(
                onPressed: _step < steps.length - 1 ? () => _go(1) : () => Navigator.pop(context),
                child: Text(_step < steps.length - 1 ? 'Next' : 'Done'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
