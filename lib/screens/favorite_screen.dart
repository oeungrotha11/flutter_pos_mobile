import 'dart:math' as math;
import 'package:flutter/material.dart';

class FavoriteScreen extends StatefulWidget {
  const FavoriteScreen({super.key});

  @override
  State<FavoriteScreen> createState() => _FavoriteScreenState();
}

class _FavoriteScreenState extends State<FavoriteScreen> {
  double _positionX = 0;
  double _size = 100;
  bool _facingLeft = false;

  static const double _minSize = 100;
  static const double _maxSize = 200;

  void _moveRight(double screenWidth) {
    setState(() {
      _size = (_size + 20).clamp(_minSize, _maxSize);
      _facingLeft = true;
      final maxX = screenWidth - _size;
      _positionX = (_positionX + 20).clamp(0, maxX);
    });
  }

  void _moveLeft() {
    setState(() {
      _size = (_size - 20).clamp(_minSize, _maxSize);
      _facingLeft = false;
      _positionX = (_positionX - 20).clamp(0, double.infinity);
    });
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            AnimatedPositioned(
              duration: const Duration(milliseconds: 250),
              left: _positionX,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                width: _size,
                height: _size,
                transformAlignment: Alignment.center,
                transform: Matrix4.rotationY(_facingLeft ? math.pi : 0),
                child: Image.asset('assets/images/dog.png'),
              ),
            ),
            Positioned(
              bottom: 40,
              left: 0,
              right: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ElevatedButton(
                    onPressed: _moveLeft,
                    child: const Text('left'),
                  ),
                  const SizedBox(width: 20),
                  ElevatedButton(
                    onPressed: () => _moveRight(screenWidth),
                    child: const Text('right'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}