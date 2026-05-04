# Mac桌面贪吃蛇 (A Native macOS Snake Game)

[English](#english) | [中文](#chinese)

---

<a name="chinese"></a>

## 中文介绍

一个基于 Swift 和 AppKit 构建的纯原生 macOS 桌面贪吃蛇游戏。它利用独立的无边框窗口技术，让蛇在你的桌面所有窗口之上自由游走，而不干扰你的正常工作。

### 主要功能
- **独立窗口机制**：蛇的每一节身体和食物都是独立的 `NSWindow`。
- **不抢占焦点**：游戏在后台运行，不会干扰键盘输入或窗口切换。
- **状态栏控制**：通过 macOS 顶部状态栏快速开启、暂停或调整速度。
- **皮肤系统**：内置经典终端、赛博霓虹、光电折射三种极具质感的皮肤。
- **本地积分榜**：自动记录你的最高得分。
- **动态调速**：支持从“佛系”到“狂暴”的实时速度调节。

### 系统要求
- macOS 14.0 或更高版本。
- 需要在“系统设置 -> 隐私与安全性 -> 辅助功能”中授予权限以启用全局控制。

### 如何从源码运行
1. 克隆仓库：`git clone https://github.com/kairkiss/a-native-macos-snake-game.git`
2. 进入目录：`cd a-native-macos-snake-game`
3. 编译运行：`swift run -c release`

---

<a name="english"></a>

## English Introduction

A pure native macOS desktop Snake game built with Swift and AppKit. It utilizes independent borderless window technology, allowing the snake to roam freely above all windows on your desktop without interfering with your normal work.

### Key Features
- **Independent Window Mechanism**: Each segment of the snake and the food is an independent `NSWindow`.
- **Non-Focus Stealing**: The game runs in the background and does not interfere with keyboard input or window switching.
- **Status Bar Control**: Quickly start, pause, or adjust speed via the macOS top status bar.
- **Skin System**: Built-in Classic Terminal, Cyberpunk Neon, and Optical Prism skins with high-quality textures.
- **Local Leaderboard**: Automatically records your highest scores.
- **Dynamic Speed Tuning**: Supports real-time speed adjustment from "Zen" to "Berserk".

### System Requirements
- macOS 14.0 or higher.
- Requires granting permissions in "System Settings -> Privacy & Security -> Accessibility" to enable global control.

### How to Run from Source
1. Clone the repository: `git clone https://github.com/kairkiss/a-native-macos-snake-game.git`
2. Enter the directory: `cd a-native-macos-snake-game`
3. Build and run: `swift run -c release`

## License
This project is licensed under the [MIT](LICENSE) License.
