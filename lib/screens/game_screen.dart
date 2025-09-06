import 'package:flutter/material.dart';
import 'package:flutter/material.dart';
import '../widgets/game_board.dart';
import '../widgets/dice_panel.dart';
import '../models/game_model.dart';
import 'player_setup_screen.dart';

class GameScreen extends StatefulWidget {
  final Map<String, int>? gameSettings;
  
  const GameScreen({Key? key, this.gameSettings}) : super(key: key);

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late GameModel gameModel;
  bool _showingResults = false;

  @override
  void initState() {
    super.initState();
    gameModel = GameModel();
    
    if (widget.gameSettings != null) {
      final playerCount = widget.gameSettings!['playerCount'] ?? 2;
      final boardSize = widget.gameSettings!['boardSize'] ?? 20;
      
      gameModel.setBoardSize(boardSize);
      gameModel.initializePlayers(playerCount);
      gameModel.startGame();
    } else {
      // 如果没有指定游戏设置，显示设置界面
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _showPlayerSetup();
      });
    }
  }

  void _showPlayerSetup() async {
    final gameSettings = await Navigator.of(context).push<Map<String, int>>(
      MaterialPageRoute(
        builder: (context) => const PlayerSetupScreen(),
      ),
    );
    
    if (gameSettings != null && mounted) {
      final playerCount = gameSettings['playerCount'] ?? 2;
      final boardSize = gameSettings['boardSize'] ?? 20;
      
      gameModel.setBoardSize(boardSize);
      gameModel.initializePlayers(playerCount);
      gameModel.startGame();
      setState(() {});
    }
  }

  void _onDiceRolled(int totalPoints) async {
    if (!gameModel.gameStarted) return;
    
    final currentPlayer = gameModel.currentPlayer;
    if (currentPlayer == null || currentPlayer.isMoving) return;
    
    // 使用动画移动
    await gameModel.movePlayerAnimated(totalPoints, (newPosition) {
      setState(() {}); // 更新UI显示移动过程
    });
    
    // 动画结束后更新状态
    setState(() {
      // 检查游戏是否结束
      if (gameModel.isGameFinished && !_showingResults) {
        _showingResults = true;
        Future.delayed(const Duration(milliseconds: 500), () {
          _showGameResults();
        });
      }
    });
  }
  
  void _showGameResults() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('🏆 游戏结束'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('最终排名：'),
            const SizedBox(height: 10),
            Text(
              gameModel.getRankingInfo(),
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              _resetGame();
            },
            child: const Text('重新开始'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              _showPlayerSetup();
            },
            child: const Text('重新设置'),
          ),
        ],
      ),
    );
  }

  void _resetGame() {
    setState(() {
      gameModel.reset();
      _showingResults = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!gameModel.gameStarted) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('飞行棋游戏'),
          backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        ),
        body: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('飞行棋游戏'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(
            onPressed: _resetGame,
            icon: const Icon(Icons.refresh),
            tooltip: '重新开始',
          ),
          IconButton(
            onPressed: _showPlayerSetup,
            icon: const Icon(Icons.settings),
            tooltip: '重新设置',
          ),
        ],
      ),
      body: Column(
        children: [
          // 游戏信息显示区域
          _buildGameInfo(),
          
          // 游戏棋盘
          Expanded(
            flex: 3,
            child: GameBoard(gameModel: gameModel),
          ),
          
          // 骰子控制面板
          Expanded(
            flex: 1,
            child: DicePanel(
              onDiceRolled: _onDiceRolled,
              enabled: !gameModel.isGameFinished && gameModel.gameStarted,
              currentPlayer: gameModel.currentPlayer,
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildGameInfo() {
    if (!gameModel.gameStarted || gameModel.players.isEmpty) {
      return const SizedBox.shrink();
    }
    
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // 当前玩家信息
          if (gameModel.currentPlayer != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: gameModel.currentPlayer!.color.withOpacity(0.2),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: gameModel.currentPlayer!.color, width: 2),
              ),
              child: Text(
                '当前玩家: ${gameModel.currentPlayer!.name}',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: gameModel.currentPlayer!.color,
                ),
              ),
            ),
          
          const SizedBox(height: 12),
          
          // 玩家状态显示
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: gameModel.players.map((player) {
                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: player.color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: player.color,
                      width: player == gameModel.currentPlayer ? 3 : 1,
                    ),
                  ),
                  child: Column(
                    children: [
                      Container(
                        width: 20,
                        height: 20,
                        decoration: BoxDecoration(
                          color: player.color,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.black, width: 1),
                        ),
                        child: Center(
                          child: Text(
                            '${player.id + 1}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        player.name,
                        style: const TextStyle(fontSize: 10),
                      ),
                      Text(
                        '${player.position}/${gameModel.totalPositions}',
                        style: const TextStyle(fontSize: 8),
                      ),
                      if (player.isFinished)
                        const Icon(
                          Icons.emoji_events,
                          color: Colors.amber,
                          size: 12,
                        ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
          
          // 排名信息
          if (gameModel.getRankingInfo().isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                gameModel.getRankingInfo(),
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.green,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
        ],
      ),
    );
  }
}