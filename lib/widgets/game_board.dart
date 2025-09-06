import 'package:flutter/material.dart';
import 'package:flutter/material.dart';
import 'dart:math';
import '../models/game_model.dart';

class GameBoard extends StatelessWidget {
  final GameModel gameModel;

  const GameBoard({Key? key, required this.gameModel}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16.0),
      child: CustomPaint(
        painter: GameBoardPainter(gameModel),
        child: Container(),
      ),
    );
  }
}

class GameBoardPainter extends CustomPainter {
  final GameModel gameModel;
  
  GameBoardPainter(this.gameModel);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.brown
      ..strokeWidth = 3.0
      ..style = PaintingStyle.stroke;

    final fillPaint = Paint()
      ..style = PaintingStyle.fill;

    // 计算棋盘布局 - 使用正方形格子
    final int totalCells = gameModel.totalPositions;
    final int cols = (sqrt(totalCells).ceil()).clamp(5, 20); // 动态计算列数
    final int rows = (totalCells / cols).ceil();
    
    // 确保格子是正方形
    final double cellSize = min(size.width / cols, size.height / rows);
    final double boardWidth = cellSize * cols;
    final double boardHeight = cellSize * rows;
    
    // 居中显示棋盘
    final double offsetX = (size.width - boardWidth) / 2;
    final double offsetY = (size.height - boardHeight) / 2;

    // 绘制棋盘格子
    for (int i = 0; i < gameModel.totalPositions; i++) {
      final position = _getGridPosition(i, cols);
      final rect = Rect.fromLTWH(
        offsetX + position.x * cellSize,
        offsetY + position.y * cellSize,
        cellSize,
        cellSize,
      );

      // 设置格子颜色
      if (i == 0) {
        fillPaint.color = Colors.green.withOpacity(0.3); // 第1格（起点下一格）
      } else if (i == gameModel.totalPositions - 1) {
        fillPaint.color = Colors.red.withOpacity(0.3); // 终点
      } else {
        fillPaint.color = Colors.blue.withOpacity(0.1); // 普通格子
      }

      // 填充格子
      canvas.drawRect(rect, fillPaint);
      // 绘制边框
      canvas.drawRect(rect, paint);

      // 绘制格子编号
      final textPainter = TextPainter(
        text: TextSpan(
          text: '${i + 1}',
          style: const TextStyle(
            color: Colors.black,
            fontSize: 10,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.ltr,
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(
          rect.left + (cellSize - textPainter.width) / 2,
          rect.top + 5,
        ),
      );

      // 绘制起点和终点标识
      if (i == 0) {
        _drawText(canvas, '第1格', rect, Colors.green, cellSize);
      } else if (i == gameModel.totalPositions - 1) {
        _drawText(canvas, '终点', rect, Colors.red, cellSize);
      }
    }

    // 绘制起点位置（在棋盘外部）
    final startPointRect = Rect.fromLTWH(
      offsetX - cellSize - 10,
      offsetY + boardHeight / 2 - cellSize / 2,
      cellSize,
      cellSize,
    );
    
    fillPaint.color = Colors.orange.withOpacity(0.3);
    canvas.drawRect(startPointRect, fillPaint);
    canvas.drawRect(startPointRect, paint);
    
    final startTextPainter = TextPainter(
      text: const TextSpan(
        text: '起点',
        style: TextStyle(
          color: Colors.orange,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    startTextPainter.layout();
    startTextPainter.paint(
      canvas,
      Offset(
        startPointRect.left + (cellSize - startTextPainter.width) / 2,
        startPointRect.top + (cellSize - startTextPainter.height) / 2,
      ),
    );

    // 绘制所有玩家的棋子
    for (var player in gameModel.players) {
      late double centerX;
      late double centerY;
      
      if (player.position == 0) {
        // 在起点位置
        centerX = startPointRect.left + cellSize / 2;
        centerY = startPointRect.top + cellSize / 2;
      } else if (player.position >= gameModel.totalPositions) {
        // 在终点位置
        final position = _getGridPosition(gameModel.totalPositions - 1, cols);
        centerX = offsetX + position.x * cellSize + cellSize / 2;
        centerY = offsetY + position.y * cellSize + cellSize / 2;
      } else {
        // 在正常位置（position 1 对应 index 0）
        final position = _getGridPosition(player.position - 1, cols);
        centerX = offsetX + position.x * cellSize + cellSize / 2;
        centerY = offsetY + position.y * cellSize + cellSize / 2;
      }

      // 如果多个玩家在同一位置，调整位置
      final playersInSamePosition = gameModel.players
          .where((p) => p.position == player.position)
          .toList();
      
      double offsetPosX = 0;
      double offsetPosY = 0;
      
      if (playersInSamePosition.length > 1) {
        final playerIndex = playersInSamePosition.indexOf(player);
        const radius = 12.0;
        final angle = (playerIndex * 2 * 3.14159) / playersInSamePosition.length;
        offsetPosX = radius * cos(angle);
        offsetPosY = radius * sin(angle);
      }

      final piecePaint = Paint()
        ..color = player.color
        ..style = PaintingStyle.fill;

      // 计算棋子大小
      final pieceRadius = (cellSize * 0.15).clamp(8.0, 20.0);

      // 绘制棋子（圆形）
      canvas.drawCircle(
        Offset(centerX + offsetPosX, centerY + offsetPosY),
        pieceRadius,
        piecePaint,
      );

      // 绘制棋子边框
      final borderPaint = Paint()
        ..color = Colors.black
        ..strokeWidth = 2.0
        ..style = PaintingStyle.stroke;

      canvas.drawCircle(
        Offset(centerX + offsetPosX, centerY + offsetPosY),
        pieceRadius,
        borderPaint,
      );
      
      // 在棋子上绘制玩家编号
      final textPainter = TextPainter(
        text: TextSpan(
          text: '${player.id + 1}',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 8,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.ltr,
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(
          centerX + offsetPosX - textPainter.width / 2,
          centerY + offsetPosY - textPainter.height / 2,
        ),
      );
    }
  }

  GridPosition _getGridPosition(int index, int cols) {
    final row = index ~/ cols;
    int col;
    
    // 蛇形路径：奇数行从右到左，偶数行从左到右
    if (row % 2 == 0) {
      col = index % cols;
    } else {
      col = cols - 1 - (index % cols);
    }
    
    return GridPosition(col.toDouble(), row.toDouble());
  }

  void _drawText(Canvas canvas, String text, Rect rect, Color color, double cellSize) {
    final textPainter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: (cellSize * 0.12).clamp(8.0, 12.0),
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(
        rect.left + (rect.width - textPainter.width) / 2,
        rect.bottom - textPainter.height - 5,
      ),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class GridPosition {
  final double x;
  final double y;
  
  GridPosition(this.x, this.y);
}