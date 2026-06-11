import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../logic/game_state.dart';
import 'cell_widget.dart';

class BoardWidget extends StatelessWidget {
  const BoardWidget({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Consumer<GameState>(
      builder: (context, gameState, child) {
        return InteractiveViewer(
          constrained: false, // Allows free panning for boards that are larger than screen
          minScale: 0.5,
          maxScale: 3.0,
          boundaryMargin: const EdgeInsets.all(40.0),
          child: Container(
            decoration: const BoxDecoration(
              border: Border(
                top: BorderSide(color: Color(0xFF808080), width: 3),
                left: BorderSide(color: Color(0xFF808080), width: 3),
                bottom: BorderSide(color: Colors.white, width: 3),
                right: BorderSide(color: Colors.white, width: 3),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: List.generate(gameState.difficulty.rows, (r) {
                return Row(
                  mainAxisSize: MainAxisSize.min,
                  children: List.generate(gameState.difficulty.cols, (c) {
                    return SizedBox(
                      width: 24,
                      height: 24,
                      child: CellWidget(
                        cell: gameState.grid[r][c],
                        onTap: () => gameState.interactWithCell(r, c),
                        onLongPress: () => gameState.toggleFlag(r, c),
                      ),
                    );
                  }),
                );
              }),
            ),
          ),
        );
      },
    );
  }
}
