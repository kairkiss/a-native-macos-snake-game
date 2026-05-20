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
- 需要在“系统设置 -> 隐私与安全性 -> 辅助功能”中授予权限以启用全局键盘控制。

### 🔑 小白权限指南
为了让蛇蛇在其它窗口处于前台时，也能全局响应您的方向键控制，请参考以下设置：

#### 1. 如果是从 `WindowSnake.app` 启动（推荐）：
1. 打开应用，在设置页面点击**「立即申请并打开隐私设置」**，系统会弹出授权提醒，并自动为您打开「系统设置 -> 隐私与安全性 -> 辅助功能」页面。
2. 在列表中找到 **Window Snake** 并将开关打开。
3. 返回应用大厅，点击**「手动重新检查权限」**，指示灯变为绿色即可开始全局游戏。
4. **常见问题**：
   * 如果列表里没有 Window Snake，可以点击授权按钮触发系统弹窗，或手动将 `WindowSnake.app` 拖入系统辅助功能列表中。
   * 若授权后仍然显示为未开启，可再次点击大厅的“重新检查”或尝试退出 App 后重新打开。

#### 2. 如果是从源码 `swift run` 启动：
* macOS 的辅助功能授权是绑定到启动可执行文件的父进程上的。
* 您需要前往「系统设置 -> 隐私与安全性 -> 辅助功能」，给 **终端 (Terminal.app)** 或您所使用的开发工具（如 VS Code、Xcode）授予辅助功能权限。

#### 3. 极速免授权本地玩耍：
* 如果您不想开启任何全局系统权限，完全没有问题！
* **只需保持大厅窗口在前台激活状态**，同样可以使用键盘方向键正常游戏（此时状态指示灯为橙色，表示仅本地聚焦控制）。

### 如何从源码运行与打包 (.app)
1. 克隆仓库：`git clone https://github.com/kairkiss/a-native-macos-snake-game.git`
2. 进入目录：`cd a-native-macos-snake-game/WindowSnake`
3. 运行项目：`swift run -c release`
4. 自动化打包 app：`./scripts/build_app.sh` (生成的 `WindowSnake.app` 和 `.zip` 包将位于 `dist/` 目录下)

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

### 🔑 Accessibility Guide
To allow the snake to respond to arrow keys globally when other windows are in focus, please follow these steps:

#### 1. Running from `WindowSnake.app` (Recommended):
1. Open the App, go to Settings, and click **"立即申请并打开隐私设置"** (Request Permission). The system will prompt you and open System Settings.
2. Toggle the switch for **Window Snake** on in the Accessibility list.
3. Return to the lobby and click **"手动重新检查权限"** (Manual Recheck) to refresh status.
4. **Troubleshooting**: If it doesn't appear in the list, drag `WindowSnake.app` into the Accessibility panel. If status doesn't refresh, restart the App.

#### 2. Running via `swift run`:
* macOS binds accessibility permissions to the parent process.
* You need to grant Accessibility permission to **Terminal.app** (or VS Code / Xcode).

#### 3. No-Permission Local Mode:
* Keep the Window Snake lobby focused to play directly without global permissions (indicated by the orange status dot).

### How to Run and Package from Source
1. Clone the repository: `git clone https://github.com/kairkiss/a-native-macos-snake-game.git`
2. Enter the directory: `cd a-native-macos-snake-game/WindowSnake`
3. Run project: `swift run -c release`
4. Build App bundle: `./scripts/build_app.sh` (the output bundle will be located at `dist/WindowSnake.app`)

## License
This project is licensed under the [MIT](LICENSE) License.
