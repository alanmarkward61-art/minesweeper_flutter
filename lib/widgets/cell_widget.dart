import 'package:flutter/material.dart';
import '../models/cell.dart';

class CellWidget extends StatelessWidget {
  final Cell cell;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  const CellWidget({
    Key? key,
    required this.cell,
    required this.onTap,
    required this.onLongPress,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      onLongPress: onLongPress,
      onSecondaryTap: onLongPress, // Right click on PC
      child: Container(
        decoration: BoxDecoration(
          color: cell.isRevealed && cell.exploded ? Colors.red : const Color(0xFFC0C0C0),
          border: _getBorder(),
        ),
        child: Center(
          child: _getChild(),
        ),
      ),
    );
  }

  Border _getBorder() {
    if (!cell.isRevealed) {
      return const Border(
        top: BorderSide(color: Colors.white, width: 2),
        left: BorderSide(color: Colors.white, width: 2),
        bottom: BorderSide(color: Color(0xFF808080), width: 2),
        right: BorderSide(color: Color(0xFF808080), width: 2),
      );
    }
    return Border.all(color: const Color(0xFF808080), width: 0.5);
  }

  Widget? _getChild() {
    if (cell.isFlagged) {
      return const Icon(Icons.flag, color: Colors.red, size: 16);
    }
    if (!cell.isRevealed) return null;

    if (cell.hasMine) {
      return const Icon(Icons.brightness_high, color: Colors.black, size: 16); // Bomb equivalent
    }

    if (cell.adjacentMines > 0) {
      return Text(
        '${cell.adjacentMines}',
        style: TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 16,
          color: _getNumberColor(cell.adjacentMines),
        ),
      );
    }
    return null;
  }

  Color _getNumberColor(int number) {
    switch (number) {
      case 1: return Colors.blue;
      case 2: return Colors.green;
      case 3: return Colors.red;
      case 4: return Colors.purple;
      case 5: return Colors.brown;
      case 6: return Colors.cyan;
      case 7: return Colors.black;
      case 8: return Colors.grey;
      default: return Colors.black;
    }
  }
}
