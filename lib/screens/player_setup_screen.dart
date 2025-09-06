import 'package:flutter/material.dart';

class PlayerSetupScreen extends StatefulWidget {
  const PlayerSetupScreen({Key? key}) : super(key: key);

  @override
  State<PlayerSetupScreen> createState() => _PlayerSetupScreenState();
}

class _PlayerSetupScreenState extends State<PlayerSetupScreen> {
  int _playerCount = 2;
  int _boardSize = 20;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('游戏设置'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.sports_esports,
              size: 80,
              color: Colors.blue,
            ),
            
            const SizedBox(height: 30),
            
            const Text(
              '飞行棋游戏',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Colors.blue,
              ),
            ),
            
            const SizedBox(height: 50),
            
            // 玩家数量设置
            Card(
              elevation: 8,
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  children: [
                    const Text(
                      '选择玩家数量',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    
                    const SizedBox(height: 20),
                    
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        IconButton(
                          onPressed: _playerCount > 2 ? () {
                            setState(() {
                              _playerCount--;
                            });
                          } : null,
                          icon: const Icon(Icons.remove_circle),
                          iconSize: 40,
                        ),
                        
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 10),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.blue, width: 2),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '$_playerCount',
                            style: const TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: Colors.blue,
                            ),
                          ),
                        ),
                        
                        IconButton(
                          onPressed: _playerCount < 4 ? () {
                            setState(() {
                              _playerCount++;
                            });
                          } : null,
                          icon: const Icon(Icons.add_circle),
                          iconSize: 40,
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: 20),
                    
                    // 显示玩家颜色预览
                    _buildPlayerPreview(),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 20),
            
            // 棋盘大小设置
            Card(
              elevation: 8,
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  children: [
                    const Text(
                      '选择棋盘大小',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    
                    const SizedBox(height: 20),
                    
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        IconButton(
                          onPressed: _boardSize > 20 ? () {
                            setState(() {
                              _boardSize -= 10;
                            });
                          } : null,
                          icon: const Icon(Icons.remove_circle),
                          iconSize: 30,
                        ),
                        
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.green, width: 2),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '$_boardSize 格',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.green,
                            ),
                          ),
                        ),
                        
                        IconButton(
                          onPressed: _boardSize < 100 ? () {
                            setState(() {
                              _boardSize += 10;
                            });
                          } : null,
                          icon: const Icon(Icons.add_circle),
                          iconSize: 30,
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: 10),
                    
                    Text(
                      '从起点到终点共$_boardSize个格子',
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 30),
            
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop({
                  'playerCount': _playerCount,
                  'boardSize': _boardSize,
                });
              },
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 15),
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
                textStyle: const TextStyle(fontSize: 18),
              ),
              child: const Text('开始游戏'),
            ),
            
            const SizedBox(height: 20),
            
            const Text(
              '2-4名玩家，20-100格棋盘，轮流摇骰子前进',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlayerPreview() {
    final colors = [Colors.red, Colors.blue, Colors.green, Colors.orange];
    
    return Column(
      children: [
        const Text(
          '玩家颜色:',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(_playerCount, (index) {
            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 8),
              child: Column(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: colors[index],
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.black, width: 2),
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    '玩家${index + 1}',
                    style: const TextStyle(fontSize: 12),
                  ),
                ],
              ),
            );
          }),
        ),
      ],
    );
  }
}