# 飞行棋游戏 (Pilot Chess Game)

一个使用Flutter开发的多人飞行棋游戏，支持Web端游玩。

![Flutter](https://img.shields.io/badge/Flutter-3.35.3-blue)
![Dart](https://img.shields.io/badge/Dart-3.9.2-blue)
![License](https://img.shields.io/badge/License-MIT-green)

## 🎮 游戏特色

### 多人游戏
- 🎲 支持2-4名玩家同时游戏
- 🎨 每个玩家拥有不同颜色的棋子（红、蓝、绿、橙）
- 🔄 轮流摇骰子，公平竞争
- 🏆 实时排名显示，游戏结束时展示最终排名

### 可自定义游戏设置
- 📏 可选择棋盘大小：20-100格（10的倍数）
- 🎯 起点单独显示，不占用游戏格子
- 🎲 支持1-3个骰子，增加游戏策略性

### 精美的游戏界面
- 🎨 正方形棋盘格子，视觉效果更佳
- ✨ 流畅的棋子移动动画
- 📱 响应式设计，适配不同屏幕尺寸
- 🖥️ 支持Web端运行

### 游戏体验优化
- ⚡ 快速的棋子移动动画（3倍速度）
- 👀 逐格显示移动过程，清晰可见
- 🎯 智能的多棋子位置管理，避免重叠
- 🎮 直观的用户界面和操作体验

## 🚀 快速开始

### 环境要求
- Flutter SDK 3.0+
- Dart 3.0+
- Chrome浏览器（用于Web版本）

### 安装和运行

1. **克隆项目**
   ```bash
   git clone https://github.com/Shinitongge/pilotchess.git
   cd pilotchess
   ```

2. **安装依赖**
   ```bash
   flutter pub get
   ```

3. **运行游戏**
   ```bash
   # Web版本
   flutter run -d chrome
   
   # 或指定端口
   flutter run -d chrome --web-port=8080
   ```

## 🎯 游戏规则

### 基本规则
1. **游戏开始**：所有玩家的棋子位于起点
2. **轮流摇骰子**：按顺序轮流摇骰子
3. **移动棋子**：根据骰子点数总和移动棋子
4. **获胜条件**：最先到达终点的玩家获胜

### 位置说明
- **起点**：棋盘外侧的橙色格子，不计入游戏格子数
- **第1格**：起点下一格，摇骰子1点可达
- **终点**：棋盘上的最后一格

### 特殊规则
- 棋子移动过程逐格显示，增加游戏观赏性
- 多个棋子在同一格时会自动调整位置显示
- 到达或超过终点即算完成游戏

## 📱 项目结构

```
lib/
├── main.dart                    # 应用程序入口
├── models/
│   └── game_model.dart          # 游戏数据模型和逻辑
├── screens/
│   ├── game_screen.dart         # 游戏主界面
│   └── player_setup_screen.dart # 玩家设置界面
└── widgets/
    ├── game_board.dart          # 游戏棋盘组件
    └── dice_panel.dart          # 骰子控制面板
```

## 🛠️ 技术特性

### 核心技术
- **Flutter**: 跨平台UI框架
- **Custom Painter**: 自定义绘制棋盘和棋子
- **Animation Controller**: 流畅的移动动画
- **State Management**: StatefulWidget状态管理

### 架构设计
- **模块化设计**: 清晰的代码结构，易于维护和扩展
- **组件化开发**: 可复用的UI组件
- **响应式布局**: 适配不同屏幕尺寸
- **动画系统**: 丰富的交互动画效果

## 🎨 界面截图

### 游戏设置界面
- 选择玩家数量（2-4人）
- 选择棋盘大小（20-100格）
- 颜色预览

### 游戏界面
- 当前玩家显示
- 玩家状态栏
- 正方形棋盘
- 骰子控制面板

## 🔧 开发和贡献

### 本地开发
1. Fork 本项目
2. 创建功能分支: `git checkout -b feature/your-feature`
3. 提交更改: `git commit -am 'Add some feature'`
4. 推送分支: `git push origin feature/your-feature`
5. 提交Pull Request

### 代码规范
- 遵循Dart官方代码规范
- 使用有意义的变量和函数命名
- 添加必要的注释说明
- 保持代码简洁和可读性

## 📜 版本历史

### v1.0.0 (2025-09-06)
- ✨ 初始版本发布
- 🎮 支持多人游戏（2-4人）
- 🎨 可自定义棋盘大小
- ⚡ 流畅的移动动画
- 🎲 多骰子支持
- 🖥️ Web端支持

## 📄 许可证

本项目采用 MIT 许可证 - 查看 [LICENSE](LICENSE) 文件了解详情。

## 👨‍💻 作者

**Shinitongge** - [GitHub](https://github.com/Shinitongge)

## 🙏 致谢

感谢Flutter团队提供的优秀跨平台框架，让这个项目得以实现。

---

如果你喜欢这个项目，请给它一个 ⭐ Star！