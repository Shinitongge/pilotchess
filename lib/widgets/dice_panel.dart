import 'package:flutter/material.dart';
import 'dart:math';
import '../models/game_model.dart';

class DicePanel extends StatefulWidget {
  final Function(int) onDiceRolled;
  final bool enabled;
  final Player? currentPlayer;

  const DicePanel({
    Key? key,
    required this.onDiceRolled,
    this.enabled = true,
    this.currentPlayer,
  }) : super(key: key);

  @override
  State<DicePanel> createState() => _DicePanelState();
}

class _DicePanelState extends State<DicePanel> with TickerProviderStateMixin {
  int _diceCount = 1; // 骰子数量
  List<int> _diceValues = [1]; // 每个骰子的点数
  int _totalPoints = 1; // 总点数
  bool _isRolling = false; // 是否正在摇骰子
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _rollDice() async {
    if (!widget.enabled || _isRolling) return;

    setState(() {
      _isRolling = true;
    });

    // 开始摇骰子动画
    _animationController.reset();
    _animationController.forward();

    // 模拟摇骰子过程
    final random = Random();
    for (int i = 0; i < 10; i++) {
      await Future.delayed(const Duration(milliseconds: 80));
      if (mounted) {
        setState(() {
          _diceValues = List.generate(_diceCount, (index) => random.nextInt(6) + 1);
        });
      }
    }

    // 最终结果
    await Future.delayed(const Duration(milliseconds: 100));
    if (mounted) {
      setState(() {
        _diceValues = List.generate(_diceCount, (index) => random.nextInt(6) + 1);
        _totalPoints = _diceValues.reduce((a, b) => a + b);
        _isRolling = false;
      });

      // 通知游戏逻辑
      widget.onDiceRolled(_totalPoints);
    }
  }

  void _changeDiceCount(int delta) {
    setState(() {
      _diceCount = (_diceCount + delta).clamp(1, 3);
      _diceValues = List.generate(_diceCount, (index) => 1);
      _totalPoints = _diceCount;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            // 当前玩家信息
            if (widget.currentPlayer != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: widget.currentPlayer!.color.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: widget.currentPlayer!.color, width: 2),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: widget.currentPlayer!.color,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.black, width: 1),
                      ),
                      child: Center(
                        child: Text(
                          '${widget.currentPlayer!.id + 1}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${widget.currentPlayer!.name}的回合',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: widget.currentPlayer!.color,
                      ),
                    ),
                  ],
                ),
              ),
            
            // 骰子数量选择
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('骰子数量: ', style: TextStyle(fontSize: 16)),
                IconButton(
                  onPressed: _diceCount > 1 ? () => _changeDiceCount(-1) : null,
                  icon: const Icon(Icons.remove_circle),
                ),
                Text(
                  '$_diceCount',
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                IconButton(
                  onPressed: _diceCount < 3 ? () => _changeDiceCount(1) : null,
                  icon: const Icon(Icons.add_circle),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // 骰子显示区域
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: _diceValues.asMap().entries.map((entry) {
                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 8),
                  child: AnimatedBuilder(
                    animation: _animationController,
                    builder: (context, child) {
                      return Transform.rotate(
                        angle: _isRolling ? _animationController.value * 4 * pi : 0,
                        child: DiceWidget(
                          value: entry.value,
                          size: 60,
                        ),
                      );
                    },
                  ),
                );
              }).toList(),
            ),

            const SizedBox(height: 16),

            // 总点数显示
            Text(
              '总点数: $_totalPoints',
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.blue,
              ),
            ),

            const SizedBox(height: 8),

            // 摇骰子按钮
            ElevatedButton(
              onPressed: (widget.enabled && 
                         !_isRolling && 
                         (widget.currentPlayer == null || !widget.currentPlayer!.isMoving)) 
                        ? _rollDice 
                        : null,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
              ),
              child: Text(
                _isRolling 
                  ? '摇骰子中...' 
                  : (widget.currentPlayer != null && widget.currentPlayer!.isMoving)
                    ? '棋子移动中...'
                    : '摇骰子',
                style: const TextStyle(fontSize: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class DiceWidget extends StatelessWidget {
  final int value;
  final double size;

  const DiceWidget({
    Key? key,
    required this.value,
    this.size = 50,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.black, width: 2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 4,
            offset: const Offset(2, 2),
          ),
        ],
      ),
      child: CustomPaint(
        painter: DiceDotPainter(value),
      ),
    );
  }
}

class DiceDotPainter extends CustomPainter {
  final int value;

  DiceDotPainter(this.value);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.black
      ..style = PaintingStyle.fill;

    final double dotRadius = size.width * 0.08;
    final double centerX = size.width / 2;
    final double centerY = size.height / 2;
    final double quarter = size.width / 4;

    switch (value) {
      case 1:
        canvas.drawCircle(Offset(centerX, centerY), dotRadius, paint);
        break;
      case 2:
        canvas.drawCircle(Offset(quarter, quarter), dotRadius, paint);
        canvas.drawCircle(Offset(size.width - quarter, size.height - quarter), dotRadius, paint);
        break;
      case 3:
        canvas.drawCircle(Offset(quarter, quarter), dotRadius, paint);
        canvas.drawCircle(Offset(centerX, centerY), dotRadius, paint);
        canvas.drawCircle(Offset(size.width - quarter, size.height - quarter), dotRadius, paint);
        break;
      case 4:
        canvas.drawCircle(Offset(quarter, quarter), dotRadius, paint);
        canvas.drawCircle(Offset(size.width - quarter, quarter), dotRadius, paint);
        canvas.drawCircle(Offset(quarter, size.height - quarter), dotRadius, paint);
        canvas.drawCircle(Offset(size.width - quarter, size.height - quarter), dotRadius, paint);
        break;
      case 5:
        canvas.drawCircle(Offset(quarter, quarter), dotRadius, paint);
        canvas.drawCircle(Offset(size.width - quarter, quarter), dotRadius, paint);
        canvas.drawCircle(Offset(centerX, centerY), dotRadius, paint);
        canvas.drawCircle(Offset(quarter, size.height - quarter), dotRadius, paint);
        canvas.drawCircle(Offset(size.width - quarter, size.height - quarter), dotRadius, paint);
        break;
      case 6:
        canvas.drawCircle(Offset(quarter, quarter), dotRadius, paint);
        canvas.drawCircle(Offset(size.width - quarter, quarter), dotRadius, paint);
        canvas.drawCircle(Offset(quarter, centerY), dotRadius, paint);
        canvas.drawCircle(Offset(size.width - quarter, centerY), dotRadius, paint);
        canvas.drawCircle(Offset(quarter, size.height - quarter), dotRadius, paint);
        canvas.drawCircle(Offset(size.width - quarter, size.height - quarter), dotRadius, paint);
        break;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}