import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import '../models/cell.dart';

enum Difficulty {
  beginner(9, 9, 10),
  intermediate(16, 16, 40),
  expert(30, 16, 99); // Optimized for portrait mode (30 rows, 16 cols)

  final int rows;
  final int cols;
  final int mines;

  const Difficulty(this.rows, this.cols, this.mines);
}

enum GameStatus { idle, playing, won, lost }
enum InteractionMode { reveal, flag }

class GameState extends ChangeNotifier {
  Difficulty difficulty = Difficulty.beginner;
  late List<List<Cell>> grid;
  int flagsPlaced = 0;
  GameStatus status = GameStatus.idle;
  InteractionMode currentMode = InteractionMode.reveal;
  
  bool isFirstClick = true;
  int timeElapsed = 0;
  Timer? _timer;

  GameState() {
    _initializeGrid();
  }

  void setDifficulty(Difficulty diff) {
    difficulty = diff;
    _initializeGrid();
    notifyListeners();
  }

  void resetGame() {
    _initializeGrid();
    notifyListeners();
  }

  void toggleMode() {
    currentMode = currentMode == InteractionMode.reveal 
        ? InteractionMode.flag 
        : InteractionMode.reveal;
    notifyListeners();
  }

  void _initializeGrid() {
    _stopTimer();
    timeElapsed = 0;
    grid = List.generate(
      difficulty.rows,
      (r) => List.generate(
        difficulty.cols,
        (c) => Cell(row: r, col: c),
      ),
    );
    flagsPlaced = 0;
    status = GameStatus.idle;
    isFirstClick = true;
  }

  void _placeMines(int firstClickRow, int firstClickCol) {
    int minesPlaced = 0;
    final random = Random();

    while (minesPlaced < difficulty.mines) {
      int r = random.nextInt(difficulty.rows);
      int c = random.nextInt(difficulty.cols);

      // Do not place mine on the first click
      if (!grid[r][c].hasMine && (r != firstClickRow || c != firstClickCol)) {
        grid[r][c].hasMine = true;
        minesPlaced++;
      }
    }

    for (int r = 0; r < difficulty.rows; r++) {
      for (int c = 0; c < difficulty.cols; c++) {
        if (!grid[r][c].hasMine) {
          grid[r][c].adjacentMines = _countAdjacentMines(r, c);
        }
      }
    }
  }

  int _countAdjacentMines(int row, int col) {
    int count = 0;
    for (int i = -1; i <= 1; i++) {
      for (int j = -1; j <= 1; j++) {
        int nr = row + i;
        int nc = col + j;
        if (nr >= 0 && nr < difficulty.rows && nc >= 0 && nc < difficulty.cols) {
          if (grid[nr][nc].hasMine) count++;
        }
      }
    }
    return count;
  }

  void interactWithCell(int row, int col) {
    if (status == GameStatus.lost || status == GameStatus.won) return;
    Cell cell = grid[row][col];
    
    if (cell.isRevealed) return;

    if (currentMode == InteractionMode.flag) {
      toggleFlag(row, col);
    } else {
      if (cell.isFlagged) return; // Prevent digging a flagged cell
      revealCell(row, col);
    }
  }

  void revealCell(int row, int col) {
    if (status == GameStatus.lost || status == GameStatus.won) return;
    
    Cell cell = grid[row][col];
    if (cell.isRevealed || cell.isFlagged) return;

    if (isFirstClick) {
      isFirstClick = false;
      status = GameStatus.playing;
      _placeMines(row, col);
      _startTimer();
    }

    if (cell.hasMine) {
      status = GameStatus.lost;
      _stopTimer();
      _revealAllMines();
      cell.exploded = true;
      notifyListeners();
      return;
    }

    _floodFill(row, col);
    _checkWinCondition();
    notifyListeners();
  }

  void _floodFill(int row, int col) {
    if (row < 0 || row >= difficulty.rows || col < 0 || col >= difficulty.cols) return;
    Cell cell = grid[row][col];

    if (cell.isRevealed || cell.isFlagged || cell.hasMine) return;

    cell.isRevealed = true;

    if (cell.adjacentMines == 0) {
      for (int i = -1; i <= 1; i++) {
        for (int j = -1; j <= 1; j++) {
          if (i != 0 || j != 0) {
            _floodFill(row + i, col + j);
          }
        }
      }
    }
  }

  void toggleFlag(int row, int col) {
    if (status == GameStatus.lost || status == GameStatus.won) return;
    
    Cell cell = grid[row][col];
    if (cell.isRevealed) return;

    if (cell.isFlagged) {
      cell.isFlagged = false;
      flagsPlaced--;
    } else {
      if (flagsPlaced < difficulty.mines) {
        cell.isFlagged = true;
        flagsPlaced++;
      }
    }
    notifyListeners();
  }

  void _revealAllMines() {
    for (var row in grid) {
      for (var cell in row) {
        if (cell.hasMine) {
          cell.isRevealed = true;
        }
      }
    }
  }

  void _checkWinCondition() {
    int revealedCount = 0;
    for (var row in grid) {
      for (var cell in row) {
        if (cell.isRevealed) revealedCount++;
      }
    }
    int totalSafeCells = (difficulty.rows * difficulty.cols) - difficulty.mines;
    if (revealedCount == totalSafeCells) {
      status = GameStatus.won;
      _stopTimer();
    }
  }

  void _startTimer() {
    timeElapsed = 0;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      timeElapsed++;
      notifyListeners();
    });
  }

  void _stopTimer() {
    _timer?.cancel();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
