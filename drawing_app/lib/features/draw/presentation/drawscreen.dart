import 'package:drawing_app/features/draw/models/stroke.dart';
import 'package:flutter/material.dart';

class Drawscreen extends StatefulWidget {
  const Drawscreen({super.key});

  @override
  State<Drawscreen> createState() => _DrawscreenState();
}

class _DrawscreenState extends State<Drawscreen> {
  List<Stroke> _strokes = [];
  List<Stroke> _redoStrokes = [];
  List<Offset> _currentPoints = [];
  Color _selectedColor = Colors.black;
  double _brushSize = 4.0;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Paint Your Dreams")),
      body: Column(
        children: [
          Expanded(
            child: GestureDetector(
              onPanStart: (details) {
                setState(() {
                  _currentPoints.add(details.localPosition);
                });
              },
              onPanUpdate: (details) {
                setState(() {
                  _currentPoints.add(details.localPosition);
                });
              },
              onPanEnd: (details) {
                setState(() {
                  _strokes.add(
                    Stroke(
                      points: List.from(_currentPoints),
                      color: _selectedColor,
                      brushSize: _brushSize,
                    ),
                  );
                  _currentPoints = [];
                  _redoStrokes = [];
                });
              },
              child: CustomPaint(
                painter: DrawPainter(
                  strokes: _strokes,
                  currentPoint: _currentPoints,
                  currentColor: _selectedColor,
                  currentBrushSize: _brushSize,
                ),
                size: Size.infinite,
              ),
            ),
          ),
          _buildToolbar(),
        ],
      ),
    );
  }

  Widget _buildToolbar() {
    return Container(
      color: Colors.grey[200],
      padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Icons.undo),
            onPressed: _strokes.isNotEmpty
                ? () {
                    setState(() {
                      _redoStrokes.add(_strokes.removeLast());
                    });
                  }
                : null,
          ),
          IconButton(
            icon: const Icon(Icons.redo),
            onPressed: _redoStrokes.isNotEmpty
                ? () {
                    setState(() {
                      _strokes.add(_redoStrokes.removeLast());
                    });
                  }
                : null,
          ),
          //brush size
          DropdownButton(
            value: _brushSize,
            items: [
              DropdownMenuItem(value: 2.0, child: Text('small')),
              DropdownMenuItem(value: 4.0, child: Text('medium')),
              DropdownMenuItem(value: 8.0, child: Text('large')),
            ],
            onChanged: (value) {
              setState(() {
                _brushSize = value!;
              });
            },
          ),

          //color picker and show all color when it clicked
          GestureDetector(
            onTap:
                _showColorPickerBottomSheet, // Panggil method baru untuk menampilkan pilihan
            child: Row(
              children: [
                const Text("Color: "),
                const SizedBox(width: 8),
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: _selectedColor,
                    shape: BoxShape.circle,
                    border: Border.all(width: 2.0, color: Colors.white),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Widget _buildColorPicker() {
  //   final colors = [
  //     Colors.black,
  //     Colors.red,
  //     Colors.green,
  //     Colors.blue,
  //     Colors.yellow,
  //     Colors.purple,
  //     Colors.orange,
  //     Colors.brown,
  //     Colors.pink,
  //     Colors.grey,
  //   ];

  //   return Row(
  //     children: colors
  //         .map(
  //           (color) => GestureDetector(
  //             onTap: () {
  //               setState(() {
  //                 _selectedColor = color;
  //               });
  //             },
  //             child: Container(
  //               margin: const EdgeInsets.symmetric(horizontal: 4.0),
  //               width: 36,
  //               height: 36,
  //               decoration: BoxDecoration(
  //                 color: color,
  //                 shape: BoxShape.circle,
  //                 border: _selectedColor == color
  //                     ? Border.all(width: 3.0, color: Colors.white)
  //                     : null,
  //               ),
  //             ),
  //           ),
  //         )
  //         .toList(),
  //   );
  // }
  void _showColorPickerBottomSheet() {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        final colors = [
          Colors.black, Colors.red, Colors.green, Colors.blue,
          Colors.yellow, Colors.purple, Colors.orange, Colors.brown,
          Colors.pink, Colors.grey, Colors.cyan, Colors.indigo,
          // Tambahkan warna lain jika perlu
        ];

        return Container(
          padding: const EdgeInsets.all(16.0),
          child: Wrap(
            spacing: 16.0, // Jarak horizontal antar warna
            runSpacing: 16.0, // Jarak vertikal antar baris warna
            alignment: WrapAlignment.center,
            children: colors.map((color) {
              return GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedColor = color;
                  });
                  Navigator.pop(context); // Tutup bottom sheet setelah memilih
                },
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                    border: _selectedColor == color
                        ? Border.all(
                            width: 3.0,
                            color: Theme.of(context).colorScheme.primary,
                          )
                        : Border.all(width: 1.0, color: Colors.grey.shade400),
                  ),
                ),
              );
            }).toList(),
          ),
        );
      },
    );
  }
}

class DrawPainter extends CustomPainter {
  final List<Stroke> strokes;
  final List<Offset> currentPoint;
  final Color currentColor;
  final double currentBrushSize;

  DrawPainter({
    super.repaint,
    required this.strokes,
    required this.currentPoint,
    required this.currentColor,
    required this.currentBrushSize,
  });

  @override
  void paint(Canvas canvas, Size size) {
    //draw completed strokes
    for (final stroke in strokes) {
      final paint = Paint()
        ..color = stroke.color
        ..strokeWidth = stroke.brushSize
        ..strokeCap = StrokeCap.round
        ..isAntiAlias = true;

      for (int i = 0; i < stroke.points.length - 1; i++) {
        if (stroke.points[i] != Offset.zero &&
            stroke.points[i + 1] != Offset.zero) {
          canvas.drawLine(stroke.points[i], stroke.points[i + 1], paint);
        }
      }
    }

    //draw current stroke
    final currentPaint = Paint()
      ..color = currentColor
      ..strokeWidth = currentBrushSize
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;

    for (int i = 0; i < currentPoint.length - 1; i++) {
      if (currentPoint[i] != Offset.zero &&
          currentPoint[i + 1] != Offset.zero) {
        canvas.drawLine(currentPoint[i], currentPoint[i + 1], currentPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return true;
  }
}
