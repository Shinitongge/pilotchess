import 'package:flutter/material.dart';

class Player {
  final int id;
  final String name;
  final Color color;
  int position;
  bool isFinished;
  bool isMoving; // 是否正在移动
  
  Player({
    required this.id,
    required this.name,
    required this.color,
    this.position = 0,
    this.isFinished = false,
    this.isMoving = false,
  });
  
  void moveTo(int steps, int totalPositions) {
    position += steps;
    // 如果超过终点，则停在终点
    if (position >= totalPositions) {
      position = totalPositions;
      isFinished = true;
    }
  }
  
  void reset() {
    position = 0;
    isFinished = false;
    isMoving = false;
  }
}

class GameModel {
  int _totalPositions = 20; // 棋盘总格子数（可变）
  List<Player> _players = [];
  int _currentPlayerIndex = 0;
  bool _gameStarted = false;
  List<int>? _finishedOrder; // 完成游戏的顺序
  
  int get totalPositions => _totalPositions;
  List<Player> get players => _players;
  int get currentPlayerIndex => _currentPlayerIndex;
  Player? get currentPlayer => _players.isNotEmpty ? _players[_currentPlayerIndex] : null;
  bool get gameStarted => _gameStarted;
  bool get isGameFinished => _players.isNotEmpty && _players.every((p) => p.isFinished);
  List<int> get finishedOrder => _finishedOrder ?? [];
  
  // 设置棋盘大小
  void setBoardSize(int size) {
    _totalPositions = size;
  }
  
  // 初始化玩家
  void initializePlayers(int playerCount) {
    _players.clear();
    _currentPlayerIndex = 0;
    _gameStarted = false;
    _finishedOrder = [];
    
    final colors = [
      Colors.red,
      Colors.blue,
      Colors.green,
      Colors.orange,
    ];
    
    for (int i = 0; i < playerCount; i++) {
      _players.add(Player(
        id: i,
        name: '玩家${i + 1}',
        color: colors[i % colors.length],
      ));
    }
  }
  
  // 开始游戏
  void startGame() {
    _gameStarted = true;
    _currentPlayerIndex = 0;
  }
  
  // 移动当前玩家的棋子
  void movePiece(int steps) {
    if (!_gameStarted || _players.isEmpty) return;
    
    final currentPlayer = _players[_currentPlayerIndex];
    if (currentPlayer.isFinished) {
      _nextPlayer();
      return;
    }
    
    final oldPosition = currentPlayer.position;
    currentPlayer.moveTo(steps, _totalPositions);
    
    // 如果玩家完成游戏，记录完成顺序
    if (currentPlayer.isFinished && !_finishedOrder!.contains(currentPlayer.id)) {
      _finishedOrder!.add(currentPlayer.id);
    }
    
    // 切换到下一个玩家
    _nextPlayer();
  }
  
  // 动画移动方法
  Future<void> movePlayerAnimated(int steps, Function(int) onPositionUpdate) async {
    if (!_gameStarted || _players.isEmpty) return;
    
    final currentPlayer = _players[_currentPlayerIndex];
    if (currentPlayer.isFinished || currentPlayer.isMoving) {
      return;
    }
    
    currentPlayer.isMoving = true;
    final startPosition = currentPlayer.position;
    
    // 逐步移动动画
    for (int i = 1; i <= steps; i++) {
      await Future.delayed(const Duration(milliseconds: 100)); // 加快速度：从300ms改为100ms
      
      final newPosition = startPosition + i;
      if (newPosition <= _totalPositions) {
        currentPlayer.position = newPosition;
        onPositionUpdate(newPosition);
        
        if (newPosition >= _totalPositions) {
          currentPlayer.isFinished = true;
          if (!_finishedOrder!.contains(currentPlayer.id)) {
            _finishedOrder!.add(currentPlayer.id);
          }
          break;
        }
      }
    }
    
    currentPlayer.isMoving = false;
    
    // 切换到下一个玩家
    _nextPlayer();
  }
  
  // 切换到下一个玩家
  void _nextPlayer() {
    if (_players.isEmpty) return;
    
    int attempts = 0;
    do {
      _currentPlayerIndex = (_currentPlayerIndex + 1) % _players.length;
      attempts++;
      // 防止无限循环，如果所有玩家都完成了
      if (attempts >= _players.length) break;
    } while (_players[_currentPlayerIndex].isFinished && !isGameFinished);
  }
  
  // 重置游戏
  void reset() {
    _currentPlayerIndex = 0;
    _gameStarted = false;
    _finishedOrder = [];
    for (var player in _players) {
      player.reset();
    }
  }
  
  // 获取排名信息
  String getRankingInfo() {
    if (_finishedOrder == null || _finishedOrder!.isEmpty) return '';
    
    final rankings = <String>[];
    for (int i = 0; i < _finishedOrder!.length; i++) {
      final playerId = _finishedOrder![i];
      final player = _players.firstWhere((p) => p.id == playerId);
      rankings.add('第${i + 1}名: ${player.name}');
    }
    
    return rankings.join('  ');
  }
}

class GamePosition {
  final int current;
  final int total;
  final bool isStart;
  final bool isEnd;
  
  const GamePosition({
    required this.current,
    required this.total,
    required this.isStart,
    required this.isEnd,
  });
}