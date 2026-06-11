import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../logic/game_state.dart';
import '../widgets/board_widget.dart';

class GameScreen extends StatelessWidget {
  const GameScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFC0C0C0), // Classic retro gray
      appBar: AppBar(
        backgroundColor: const Color(0xFFC0C0C0),
        elevation: 0,
        title: const Text('Minesweeper', style: TextStyle(color: Colors.black)),
        actions: [
          PopupMenuButton<Difficulty>(
            icon: const Icon(Icons.settings, color: Colors.black),
            onSelected: (Difficulty diff) {
              context.read<GameState>().setDifficulty(diff);
            },
            itemBuilder: (BuildContext context) => <PopupMenuEntry<Difficulty>>[
              const PopupMenuItem<Difficulty>(
                value: Difficulty.beginner,
                child: Text('Beginner'),
              ),
              const PopupMenuItem<Difficulty>(
                value: Difficulty.intermediate,
                child: Text('Intermediate'),
              ),
              const PopupMenuItem<Difficulty>(
                value: Difficulty.expert,
                child: Text('Expert'),
              ),
            ],
          ),
        ],
      ),
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                _buildRetroHeader(context),
                const Expanded(
                  child: Padding(
                    padding: EdgeInsets.all(8.0),
                    child: BoardWidget(),
                  ),
                ),
                _buildModeToggle(context),
              ],
            ),
            Consumer<GameState>(
              builder: (context, gameState, child) {
                if (gameState.status == GameStatus.won) {
                  return _buildCelebrationOverlay(context);
                }
                return const SizedBox.shrink();
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRetroHeader(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16.0),
      padding: const EdgeInsets.all(8.0),
      decoration: const BoxDecoration(
        border: Border(
          top: BorderSide(color: Color(0xFF808080), width: 3),
          left: BorderSide(color: Color(0xFF808080), width: 3),
          bottom: BorderSide(color: Colors.white, width: 3),
          right: BorderSide(color: Colors.white, width: 3),
        ),
      ),
      child: Consumer<GameState>(
        builder: (context, gameState, child) {
          int minesLeft = gameState.difficulty.mines - gameState.flagsPlaced;
          
          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildDigitalDisplay(minesLeft),
              _buildFaceButton(context, gameState.status),
              _buildDigitalDisplay(gameState.timeElapsed),
            ],
          );
        },
      ),
    );
  }

  Widget _buildFaceButton(BuildContext context, GameStatus status) {
    String face = '😊';
    if (status == GameStatus.won) face = '😎';
    if (status == GameStatus.lost) face = '😵';

    return GestureDetector(
      onTap: () => context.read<GameState>().resetGame(),
      child: Container(
        width: 40,
        height: 40,
        decoration: const BoxDecoration(
          color: Color(0xFFC0C0C0),
          border: Border(
            top: BorderSide(color: Colors.white, width: 2),
            left: BorderSide(color: Colors.white, width: 2),
            bottom: BorderSide(color: Color(0xFF808080), width: 2),
            right: BorderSide(color: Color(0xFF808080), width: 2),
          ),
        ),
        child: Center(
          child: Text(
            face,
            style: const TextStyle(fontSize: 24),
          ),
        ),
      ),
    );
  }

  Widget _buildDigitalDisplay(int value) {
    String displayStr = value.clamp(-99, 999).toString().padLeft(3, '0');
    return Container(
      color: Colors.black,
      padding: const EdgeInsets.all(4.0),
      child: Text(
        displayStr,
        style: const TextStyle(
          color: Colors.red,
          fontFamily: 'Courier', // Closest default monospace for digital
          fontSize: 24,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildModeToggle(BuildContext context) {
    return Consumer<GameState>(
      builder: (context, gameState, child) {
        bool isReveal = gameState.currentMode == InteractionMode.reveal;
        return Container(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('Dig', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
              const SizedBox(width: 10),
              Switch(
                value: !isReveal,
                activeColor: Colors.red,
                inactiveThumbColor: Colors.grey[700],
                inactiveTrackColor: Colors.grey[400],
                onChanged: (_) => gameState.toggleMode(),
              ),
              const SizedBox(width: 10),
              const Text('Flag', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCelebrationOverlay(BuildContext context) {
    return Positioned.fill(
      child: Container(
        color: Colors.black.withOpacity(0.6), // Dark overlay
        child: Center(
          child: Container(
            padding: const EdgeInsets.all(24.0),
            decoration: const BoxDecoration(
              color: Color(0xFFC0C0C0), // Retro gray
              border: Border(
                top: BorderSide(color: Colors.white, width: 4),
                left: BorderSide(color: Colors.white, width: 4),
                bottom: BorderSide(color: Color(0xFF808080), width: 4),
                right: BorderSide(color: Color(0xFF808080), width: 4),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  '🎉 YOU WIN! 🎉',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFC0C0C0),
                    foregroundColor: Colors.black,
                    shape: const RoundedRectangleBorder(
                      side: BorderSide(color: Colors.black, width: 2),
                    ),
                  ),
                  onPressed: () => context.read<GameState>().resetGame(),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                    child: Text('REPLAY', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
