import 'package:flutter/material.dart';
import 'package:flutter/material.dart';
import 'screens/game_screen.dart';

void main() {
  runApp(const PilotChessApp());
}

class PilotChessApp extends StatelessWidget {
  const PilotChessApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '飞行棋游戏',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: const GameScreen(), // 直接显示游戏界面，将会自动显示设置界面
      debugShowCheckedModeBanner: false,
    );
  }
}