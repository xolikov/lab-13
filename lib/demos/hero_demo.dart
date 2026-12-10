import 'package:flutter/material.dart';

const _radius = BorderRadius.all(Radius.circular(24));

class HeroDemo extends StatelessWidget {
  const HeroDemo({super.key});

  static const colors = [Colors.red, Colors.green, Colors.blue, Colors.amber];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Shared element (Hero)')),
      body: GridView.count(
        crossAxisCount: 2,
        padding: const EdgeInsets.all(16),
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        children: [
          for (final (i, color) in colors.indexed)
            GestureDetector(
              onTap: () => Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => HeroDetail(index: i, color: color),
              )),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Hero(
                    tag: 'box-$i',
                    child: ClipRRect(borderRadius: _radius, child: Container(color: color)),
                  ),
                  Center(child: _Label(i)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.index);
  final int index;

  @override
  Widget build(BuildContext context) => Hero(
        tag: 'title-$index',
        child: Material(
          color: Colors.transparent,
          child: Text(
            'Box $index',
            style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
          ),
        ),
      );
}

class HeroDetail extends StatelessWidget {
  const HeroDetail({super.key, required this.index, required this.color});
  final int index;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('box-$index')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Hero(
              tag: 'box-$index',
              child: ClipRRect(borderRadius: _radius, child: Container(height: 300, color: color)),
            ),
          ),
          _Label(index),
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text('Same tag on two routes: Flutter flies the widget between them.'),
          ),
        ],
      ),
    );
  }
}
