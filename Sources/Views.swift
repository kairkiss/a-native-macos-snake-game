import SwiftUI
import Cocoa

// MARK: - Visual Effect (Vibrancy Background)

struct VisualEffectView: NSViewRepresentable {
    var material: NSVisualEffectView.Material
    var blendingMode: NSVisualEffectView.BlendingMode
    func makeNSView(context: Context) -> NSVisualEffectView {
        let view = NSVisualEffectView()
        view.material = material
        view.blendingMode = blendingMode
        view.state = .active
        return view
    }
    func updateNSView(_ nsView: NSVisualEffectView, context: Context) {}
}

// MARK: - Obstacle Block View

struct ObstacleView: View {
    var body: some View {
        RoundedRectangle(cornerRadius: 6, style: .continuous)
            .fill(
                LinearGradient(
                    colors: [Color(white: 0.28), Color(white: 0.15)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .overlay(
                RoundedRectangle(cornerRadius: 6, style: .continuous)
                    .stroke(Color.white.opacity(0.35), lineWidth: 1.5)
            )
            .overlay(
                Image(systemName: "hand.raised.fill")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(.red.opacity(0.85))
            )
            .shadow(color: .black.opacity(0.4), radius: 3)
    }
}

// MARK: - Breathing Food View (for built-in themes)

struct BreathingFoodView: View {
    let color: Color
    @State private var breathing = false
    var body: some View {
        Circle()
            .fill(color.opacity(0.8))
            .background(.ultraThinMaterial, in: Circle())
            .overlay(Circle().stroke(Color.white.opacity(0.5), lineWidth: 1))
            .shadow(color: color, radius: breathing ? 12 : 4)
            .scaleEffect(breathing ? 1.1 : 0.9)
            .onAppear {
                withAnimation(.easeInOut(duration: 0.8).repeatForever(autoreverses: true)) {
                    breathing = true
                }
            }
    }
}

// MARK: - Main Control Sidebar Lobby

enum LobbyTab {
    case play, skinStudio, leaderboard, settings, about
}

struct MainControlView: View {
    @ObservedObject var engine: GameEngine
    @State private var activeTab: LobbyTab = .play
    
    var body: some View {
        HStack(spacing: 0) {
            // Left Sidebar
            VStack(alignment: .leading, spacing: 18) {
                // Header Logo
                HStack(spacing: 10) {
                    Image(systemName: "waveform.path")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.cyan)
                        .shadow(color: .cyan.opacity(0.6), radius: 6)
                    
                    VStack(alignment: .leading, spacing: 1) {
                        Text("Window Snake")
                            .font(.system(size: 15, weight: .bold, design: .rounded))
                        Text("桌面原生贪吃蛇")
                            .font(.system(size: 9))
                            .foregroundColor(.secondary)
                    }
                }
                .padding(.horizontal, 14)
                .padding(.top, 22)
                
                Divider().opacity(0.2)
                
                // Navigation Tabs
                VStack(spacing: 4) {
                    SidebarButton(title: "运行大厅", icon: "gamecontroller.fill", isActive: activeTab == .play) {
                        activeTab = .play
                    }
                    SidebarButton(title: "皮肤工坊", icon: "paintpalette.fill", isActive: activeTab == .skinStudio) {
                        activeTab = .skinStudio
                    }
                    SidebarButton(title: "荣誉殿堂", icon: "trophy.fill", isActive: activeTab == .leaderboard) {
                        activeTab = .leaderboard
                    }
                    SidebarButton(title: "参数设置", icon: "gearshape.fill", isActive: activeTab == .settings) {
                        activeTab = .settings
                    }
                    SidebarButton(title: "关于程序", icon: "info.circle.fill", isActive: activeTab == .about) {
                        activeTab = .about
                    }
                }
                
                Spacer()
                
                // Quit Game Button
                Button(action: {
                    NSApp.terminate(nil)
                }) {
                    HStack {
                        Image(systemName: "power")
                            .font(.system(size: 11, weight: .bold))
                        Text("退出游戏")
                            .font(.system(size: 11, weight: .semibold))
                    }
                    .foregroundColor(.red.opacity(0.8))
                    .padding(.vertical, 6)
                    .frame(maxWidth: .infinity)
                    .background(
                        RoundedRectangle(cornerRadius: 6)
                            .fill(Color.red.opacity(0.1))
                    )
                }
                .buttonStyle(.plain)
                .padding(.horizontal, 14)
                
                // Status Footer
                VStack(alignment: .leading, spacing: 6) {
                    HStack(spacing: 6) {
                        Circle()
                            .fill(engine.isAccessibilityGranted ? Color.green : Color.orange)
                            .frame(width: 8, height: 8)
                        Text(engine.isAccessibilityGranted ? "系统控制已就绪" : "仅窗口聚焦控制")
                            .font(.system(size: 10))
                            .foregroundColor(.secondary)
                    }
                    
                    if engine.isHiddenByBossKey {
                        Text("🔒 隐身状态中 (Opt+S)")
                            .font(.system(size: 9, weight: .bold))
                            .foregroundColor(.orange)
                    }
                }
                .padding(.horizontal, 14)
                .padding(.bottom, 22)
            }
            .frame(width: 170)
            .background(VisualEffectView(material: .sidebar, blendingMode: .behindWindow))
            
            Divider()
            
            // Right Content Area
            VStack(spacing: 0) {
                // Top Header of Selected Page
                HStack {
                    Text(titleForTab(activeTab))
                        .font(.system(size: 20, weight: .heavy, design: .rounded))
                    
                    Spacer()
                    
                    if engine.state == .running {
                        HStack(spacing: 6) {
                            Text("SCORE")
                                .font(.system(size: 9, weight: .bold))
                                .foregroundColor(.white.opacity(0.8))
                            Text("\(engine.score)")
                                .font(.system(.body, design: .rounded).monospacedDigit().bold())
                                .foregroundColor(.white)
                        }
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(Capsule().fill(Color.blue))
                        .shadow(color: .blue.opacity(0.4), radius: 3)
                    }
                }
                .padding(.horizontal, 24)
                .padding(.top, 20)
                .padding(.bottom, 12)
                
                Divider().opacity(0.2)
                
                // Render Page Body
                ZStack {
                    switch activeTab {
                    case .play:
                        LobbyPlayView(engine: engine)
                    case .skinStudio:
                        LobbySkinStudioView(engine: engine)
                    case .leaderboard:
                        LobbyLeaderboardView(engine: engine)
                    case .settings:
                        LobbySettingsView(engine: engine)
                    case .about:
                        LobbyAboutView()
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .background(VisualEffectView(material: .windowBackground, blendingMode: .behindWindow))
        }
        .frame(width: 620, height: 460)
        .onAppear {
            engine.checkAccessibilityPermission()
        }
    }
    
    private func titleForTab(_ tab: LobbyTab) -> String {
        switch tab {
        case .play: return "游戏大厅"
        case .skinStudio: return "皮肤工坊"
        case .leaderboard: return "荣誉殿堂"
        case .settings: return "参数设置"
        case .about: return "关于程序"
        }
    }
}

// MARK: - Sidebar Button Helper

struct SidebarButton: View {
    let title: String
    let icon: String
    let isActive: Bool
    let action: () -> Void
    
    @State private var isHovered = false
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                Image(systemName: icon)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(isActive ? .white : (isHovered ? .primary : .secondary))
                    .frame(width: 18)
                
                Text(title)
                    .font(.system(size: 13, weight: isActive ? .semibold : .regular))
                    .foregroundColor(isActive ? .white : (isHovered ? .primary : .secondary))
                
                Spacer()
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 8)
            .background(
                RoundedRectangle(cornerRadius: 6, style: .continuous)
                    .fill(isActive ? Color.blue.opacity(0.85) : (isHovered ? Color.primary.opacity(0.08) : Color.clear))
            )
        }
        .buttonStyle(.plain)
        .padding(.horizontal, 8)
        .onHover { over in
            isHovered = over
        }
    }
}

// MARK: - Lobby: Play Page

struct LobbyPlayView: View {
    @ObservedObject var engine: GameEngine
    
    var body: some View {
        VStack(spacing: 20) {
            if engine.state == .ready || engine.state == .gameOver {
                VStack(spacing: 16) {
                    // Game Over Screen Overlay
                    if engine.state == .gameOver {
                        VStack(spacing: 6) {
                            HStack(spacing: 8) {
                                Image(systemName: "xmark.octagon.fill")
                                    .foregroundColor(.red)
                                Text("游戏结束 (GAME OVER)")
                                    .font(.headline.bold())
                                    .foregroundColor(.red)
                            }
                            Text("本次得分: \(engine.score)")
                                .font(.system(size: 16, weight: .heavy, design: .rounded))
                        }
                        .padding(.vertical, 10)
                        .frame(maxWidth: .infinity)
                        .background(Color.red.opacity(0.08))
                        .cornerRadius(10)
                        .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.red.opacity(0.2), lineWidth: 1))
                        .padding(.horizontal, 20)
                    }
                    
                    // Game Mode Cards Grid
                    VStack(alignment: .leading, spacing: 8) {
                        Text("选择游戏模式")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(.secondary)
                            .padding(.horizontal, 22)
                        
                        HStack(spacing: 14) {
                            VStack(spacing: 14) {
                                GameModeCard(
                                    title: "经典大草原",
                                    subtitle: "允许穿墙、经典速度、屏幕空旷舒适。",
                                    icon: "leaf.fill",
                                    isSelected: engine.isWrapAroundEnabled && !engine.enableObstacles
                                ) {
                                    engine.isWrapAroundEnabled = true
                                    engine.enableObstacles = false
                                    engine.speedInterval = 0.1
                                }
                                
                                GameModeCard(
                                    title: "致命巨石阵",
                                    subtitle: "允许穿墙、随机布满坚硬的红砖障碍。",
                                    icon: "circle.grid.cross.fill",
                                    isSelected: engine.isWrapAroundEnabled && engine.enableObstacles
                                ) {
                                    engine.isWrapAroundEnabled = true
                                    engine.enableObstacles = true
                                    engine.speedInterval = 0.1
                                }
                            }
                            
                            VStack(spacing: 14) {
                                GameModeCard(
                                    title: "封闭回音廊",
                                    subtitle: "禁止撞墙、撞击边界立刻出局！",
                                    icon: "square.inset.filled",
                                    isSelected: !engine.isWrapAroundEnabled && !engine.enableObstacles
                                ) {
                                    engine.isWrapAroundEnabled = false
                                    engine.enableObstacles = false
                                    engine.speedInterval = 0.1
                                }
                                
                                GameModeCard(
                                    title: "混沌修罗场",
                                    subtitle: "禁止撞墙、高额速度、布满障碍物！",
                                    icon: "flame.fill",
                                    isSelected: !engine.isWrapAroundEnabled && engine.enableObstacles
                                ) {
                                    engine.isWrapAroundEnabled = false
                                    engine.enableObstacles = true
                                    engine.speedInterval = 0.06 // Faster speed for extreme mode
                                }
                            }
                        }
                        .padding(.horizontal, 20)
                    }
                    
                    // Big Play Button
                    Button(action: { engine.startGame() }) {
                        HStack(spacing: 8) {
                            Image(systemName: "play.fill")
                            Text(engine.state == .gameOver ? "重新游走" : "让蛇蛇在桌面起舞")
                        }
                        .font(.system(size: 15, weight: .bold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(
                            LinearGradient(colors: [.blue, .cyan], startPoint: .leading, endPoint: .trailing)
                        )
                        .cornerRadius(12)
                        .shadow(color: .blue.opacity(0.35), radius: 6, y: 3)
                    }
                    .buttonStyle(.plain)
                    .padding(.horizontal, 20)
                    .padding(.top, 5)
                    
                    if !engine.isAccessibilityGranted {
                        // Permission Warnings
                        VStack(spacing: 6) {
                            Text("⚠️ 未授予全局控制权限")
                                .font(.system(size: 11, weight: .bold))
                                .foregroundColor(.orange)
                            Text("游戏时需保持此大厅窗口聚焦以进行控制；若要在任何窗口下用键盘控制蛇蛇，请在系统设置中重启辅助功能授权。")
                                .font(.system(size: 9))
                                .foregroundColor(.secondary)
                                .multilineTextAlignment(.center)
                                .lineSpacing(2)
                            
                            HStack(spacing: 8) {
                                Button(action: {
                                    engine.requestAccessibilityPermission()
                                }) {
                                    Text("去开启权限")
                                        .font(.system(size: 9, weight: .bold))
                                        .foregroundColor(.white)
                                        .padding(.vertical, 4)
                                        .padding(.horizontal, 8)
                                        .background(Color.orange)
                                        .cornerRadius(4)
                                }
                                .buttonStyle(.plain)
                                
                                Button(action: {
                                    engine.checkAccessibilityPermission()
                                }) {
                                    Text("重新检查")
                                        .font(.system(size: 9, weight: .bold))
                                        .foregroundColor(.primary)
                                        .padding(.vertical, 4)
                                        .padding(.horizontal, 8)
                                        .background(Color.primary.opacity(0.1))
                                        .cornerRadius(4)
                                }
                                .buttonStyle(.plain)
                            }
                            .padding(.top, 4)
                        }
                        .padding(.vertical, 8)
                        .padding(.horizontal, 12)
                        .frame(maxWidth: .infinity)
                        .background(Color.orange.opacity(0.06))
                        .cornerRadius(8)
                        .padding(.horizontal, 20)
                        .padding(.top, 4)
                    }
                }
            } else {
                // In Game State Control Page
                VStack(spacing: 24) {
                    Spacer().frame(height: 10)
                    
                    // Current Skin Playing Display
                    HStack(spacing: 12) {
                        HStack(spacing: 4) {
                            engine.currentTheme.segmentView(isHead: true)
                                .frame(width: 20, height: 20)
                            engine.currentTheme.segmentView(isHead: false)
                                .frame(width: 20, height: 20)
                        }
                        VStack(alignment: .leading, spacing: 2) {
                            Text("当前皮肤: \(engine.currentTheme.name)")
                                .font(.system(size: 13, weight: .bold))
                            Text(engine.enableObstacles ? "模式: 障碍生存模式" : "模式: 经典生存模式")
                                .font(.system(size: 10))
                                .foregroundColor(.secondary)
                        }
                    }
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(Color.primary.opacity(0.03))
                    .cornerRadius(12)
                    .padding(.horizontal, 20)
                    
                    // Control Action Buttons
                    HStack(spacing: 20) {
                        Button(action: {
                            engine.state == .paused ? engine.resumeGame() : engine.pauseGame()
                        }) {
                            HStack(spacing: 6) {
                                Image(systemName: engine.state == .paused ? "play.fill" : "pause.fill")
                                Text(engine.state == .paused ? "继续" : "暂停")
                            }
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(Color.blue)
                            .cornerRadius(12)
                            .shadow(color: .blue.opacity(0.3), radius: 5)
                        }
                        .buttonStyle(.plain)
                        
                        Button(action: {
                            engine.stopGame()
                        }) {
                            HStack(spacing: 6) {
                                Image(systemName: "stop.fill")
                                Text("收回蛇蛇")
                            }
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(Color.red)
                            .cornerRadius(12)
                            .shadow(color: .red.opacity(0.3), radius: 5)
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.horizontal, 20)
                    
                    Spacer()
                }
            }
        }
    }
}

// MARK: - Game Mode Card Helper

struct GameModeCard: View {
    let title: String
    let subtitle: String
    let icon: String
    let isSelected: Bool
    let action: () -> Void
    
    @State private var isHovered = false
    
    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 6) {
                HStack(alignment: .top) {
                    Image(systemName: icon)
                        .font(.system(size: 16))
                        .foregroundColor(isSelected ? .cyan : .secondary)
                    
                    Spacer()
                    
                    if isSelected {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 12))
                            .foregroundColor(.cyan)
                    }
                }
                
                Text(title)
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(isSelected ? .cyan : .primary)
                
                Text(subtitle)
                    .font(.system(size: 10))
                    .foregroundColor(.secondary)
                    .lineSpacing(2)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
            }
            .padding(12)
            .frame(width: 200, height: 90)
            .background(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(isSelected ? Color.cyan.opacity(0.1) : (isHovered ? Color.primary.opacity(0.06) : Color.primary.opacity(0.03)))
                    .overlay(
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .stroke(isSelected ? Color.cyan.opacity(0.6) : Color.primary.opacity(0.08), lineWidth: 1.5)
                    )
            )
        }
        .buttonStyle(.plain)
        .onHover { over in
            isHovered = over
        }
    }
}

// MARK: - Lobby: Skin Studio Page

struct LobbySkinStudioView: View {
    @ObservedObject var engine: GameEngine
    
    // Skin Editor states
    @State private var themeName: String = "自定义皮肤"
    @State private var headShape: String = "capsule"
    @State private var bodyShape: String = "circle"
    @State private var foodShape: String = "star"
    
    @State private var headColor: Color = .blue
    @State private var bodyColor: Color = .purple
    @State private var foodColor: Color = .yellow
    
    @State private var isGradient: Bool = true
    @State private var headGradientEnd: Color = .cyan
    @State private var bodyGradientEnd: Color = .pink
    
    @State private var hasGlow: Bool = true
    @State private var glowColor: Color = .cyan
    @State private var glowRadius: Double = 8.0
    
    @State private var isEditingExisting = false
    @State private var shareCodeToImport = ""
    @State private var showImportPopup = false
    @State private var showImportError = false
    @State private var showExportToast = false
    
    var body: some View {
        VStack(spacing: 0) {
            // Horizontal Theme Previews Scroll
            VStack(alignment: .leading, spacing: 4) {
                Text("全部皮肤")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(.secondary)
                    .padding(.horizontal, 24)
                
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(0..<engine.allThemes.count, id: \.self) { i in
                            ThemeCard(
                                theme: engine.allThemes[i],
                                isSelected: engine.selectedThemeIndex == i
                            ) {
                                engine.selectedThemeIndex = i
                            }
                        }
                    }
                    .padding(.horizontal, 24)
                    .padding(.vertical, 4)
                }
            }
            .padding(.top, 6)
            
            Divider().opacity(0.2).padding(.vertical, 8)
            
            // Editor / Detail Area
            ScrollView {
                VStack(spacing: 14) {
                    // Editor Panel Header
                    HStack {
                        Text(isEditingExisting ? "⚙️ 编辑当前自定义皮肤" : "🎨 设计一款新皮肤")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(.secondary)
                        
                        Spacer()
                        
                        // Import / Export Sharing Codes Buttons
                        HStack(spacing: 10) {
                            Button(action: {
                                showImportPopup = true
                            }) {
                                Label("导入分享码", systemImage: "square.and.arrow.down")
                                    .font(.system(size: 10, weight: .bold))
                            }
                            .buttonStyle(.bordered)
                            .controlSize(.small)
                            
                            Button(action: {
                                exportSelectedTheme()
                            }) {
                                Label("复制分享码", systemImage: "square.and.arrow.up")
                                    .font(.system(size: 10, weight: .bold))
                            }
                            .buttonStyle(.bordered)
                            .controlSize(.small)
                        }
                    }
                    .padding(.horizontal, 24)
                    
                    // Form fields
                    VStack(alignment: .leading, spacing: 14) {
                        // Theme Name Text Field
                        VStack(alignment: .leading, spacing: 4) {
                            Text("皮肤名称").font(.system(size: 10, weight: .semibold)).foregroundColor(.secondary)
                            TextField("名称", text: $themeName)
                                .textFieldStyle(.roundedBorder)
                                .frame(maxWidth: .infinity)
                        }
                        
                        // Shapes Config
                        HStack(spacing: 16) {
                            VStack(alignment: .leading, spacing: 6) {
                                Text("蛇头形状").font(.system(size: 10, weight: .semibold)).foregroundColor(.secondary)
                                Picker("", selection: $headShape) {
                                    Text("圆形").tag("circle")
                                    Text("方形").tag("square")
                                    Text("胶囊").tag("capsule")
                                    Text("霓虹").tag("neon")
                                }
                                .pickerStyle(.segmented)
                            }
                            .frame(maxWidth: .infinity)
                            
                            VStack(alignment: .leading, spacing: 6) {
                                Text("蛇身形状").font(.system(size: 10, weight: .semibold)).foregroundColor(.secondary)
                                Picker("", selection: $bodyShape) {
                                    Text("圆形").tag("circle")
                                    Text("方形").tag("square")
                                    Text("胶囊").tag("capsule")
                                    Text("霓虹").tag("neon")
                                }
                                .pickerStyle(.segmented)
                            }
                            .frame(maxWidth: .infinity)
                        }
                        
                        // Food shape Selector
                        VStack(alignment: .leading, spacing: 6) {
                            Text("食物样式").font(.system(size: 10, weight: .semibold)).foregroundColor(.secondary)
                            Picker("", selection: $foodShape) {
                                Text("🔴 圆圆苹果").tag("circle")
                                Text("⭐ 璀璨星星").tag("star")
                                Text("✨ 炫丽流星").tag("sparkle")
                                Text("❤️ 温暖爱心").tag("heart")
                            }
                            .pickerStyle(.segmented)
                        }
                        
                        // Color config
                        VStack(alignment: .leading, spacing: 10) {
                            Text("配色方案").font(.system(size: 11, weight: .bold)).foregroundColor(.secondary)
                            
                            Toggle("启用双色渐变", isOn: $isGradient)
                                .toggleStyle(.checkbox)
                            
                            HStack(spacing: 20) {
                                VStack(alignment: .leading) {
                                    ColorPicker("蛇头主要颜色", selection: $headColor)
                                        .font(.system(size: 11))
                                    
                                    if isGradient {
                                        ColorPicker("蛇头渐变末端", selection: $headGradientEnd)
                                            .font(.system(size: 11))
                                    }
                                }
                                .frame(maxWidth: .infinity)
                                
                                VStack(alignment: .leading) {
                                    ColorPicker("蛇身主要颜色", selection: $bodyColor)
                                        .font(.system(size: 11))
                                    
                                    if isGradient {
                                        ColorPicker("蛇身渐变末端", selection: $bodyGradientEnd)
                                            .font(.system(size: 11))
                                    }
                                }
                                .frame(maxWidth: .infinity)
                            }
                            
                            HStack(spacing: 20) {
                                ColorPicker("食物主要颜色", selection: $foodColor)
                                    .font(.system(size: 11))
                                    .frame(maxWidth: .infinity, alignment: .leading)
                            }
                        }
                        .padding(10)
                        .background(Color.primary.opacity(0.02))
                        .cornerRadius(8)
                        
                        // Glow Config
                        VStack(alignment: .leading, spacing: 10) {
                            Toggle("开启炫彩发光阴影", isOn: $hasGlow)
                                .toggleStyle(.checkbox)
                                .font(.system(size: 11, weight: .semibold))
                            
                            if hasGlow {
                                HStack(spacing: 16) {
                                    ColorPicker("发光颜色", selection: $glowColor)
                                        .font(.system(size: 11))
                                        .frame(width: 150)
                                    
                                    HStack {
                                        Text("发光半径: \(Int(glowRadius))")
                                            .font(.system(size: 10))
                                            .foregroundColor(.secondary)
                                            .frame(width: 80, alignment: .leading)
                                        
                                        Slider(value: $glowRadius, in: 2...20)
                                            .tint(.cyan)
                                    }
                                }
                            }
                        }
                        .padding(10)
                        .background(Color.primary.opacity(0.02))
                        .cornerRadius(8)
                        
                        // Editor Buttons Group
                        HStack(spacing: 16) {
                            Button(action: saveThemeState) {
                                Label(isEditingExisting ? "保存修改" : "创建此新皮肤", systemImage: "checkmark")
                                    .font(.system(size: 12, weight: .bold))
                                    .foregroundColor(.white)
                                    .padding(.vertical, 8)
                                    .frame(maxWidth: .infinity)
                                    .background(Color.blue)
                                    .cornerRadius(8)
                            }
                            .buttonStyle(.plain)
                            
                            if isEditingExisting {
                                Button(action: deleteSelectedTheme) {
                                    Label("删除皮肤", systemImage: "trash")
                                        .font(.system(size: 12, weight: .bold))
                                        .foregroundColor(.white)
                                        .padding(.vertical, 8)
                                        .frame(width: 100)
                                        .background(Color.red.opacity(0.85))
                                        .cornerRadius(8)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.top, 6)
                    }
                    .padding(.horizontal, 24)
                    .padding(.bottom, 24)
                }
            }
        }
        .onAppear(perform: loadSelectedThemeToState)
        .onChange(of: engine.selectedThemeIndex) {
            loadSelectedThemeToState()
        }
        // Import Popup
        .sheet(isPresented: $showImportPopup) {
            VStack(spacing: 16) {
                Text("导入分享码")
                    .font(.headline)
                
                Text("请在下方输入框粘贴贪吃蛇皮肤分享码：")
                    .font(.system(size: 11))
                    .foregroundColor(.secondary)
                
                TextEditor(text: $shareCodeToImport)
                    .font(.system(.body, design: .monospaced))
                    .frame(height: 120)
                    .overlay(RoundedRectangle(cornerRadius: 6).stroke(Color.primary.opacity(0.15), lineWidth: 1))
                
                if showImportError {
                    Text("⚠️ 导入失败！请确保分享码格式正确且无多余换行。")
                        .font(.system(size: 10))
                        .foregroundColor(.red)
                }
                
                HStack(spacing: 20) {
                    Button("取消") {
                        showImportPopup = false
                        shareCodeToImport = ""
                        showImportError = false
                    }
                    .buttonStyle(.bordered)
                    
                    Button("立即解析并应用") {
                        importThemeFromCode()
                    }
                    .buttonStyle(.borderedProminent)
                }
            }
            .padding()
            .frame(width: 380, height: 260)
        }
        // Export Alert / Toast
        .alert(isPresented: $showExportToast) {
            Alert(
                title: Text("分享码已就绪"),
                message: Text("所选皮肤的分享代码已成功复制到您的系统剪切板！快发给小伙伴吧。"),
                dismissButton: .default(Text("好的"))
            )
        }
    }
    
    // MARK: - Controller Actions
    
    private func loadSelectedThemeToState() {
        let allThemesList = engine.allThemes
        guard engine.selectedThemeIndex >= 0 && engine.selectedThemeIndex < allThemesList.count else { return }
        
        if engine.selectedThemeIndex >= 3 {
            let customIdx = engine.selectedThemeIndex - 3
            if customIdx < engine.customThemes.count {
                let theme = engine.customThemes[customIdx]
                themeName = theme.name
                headShape = theme.headShape
                bodyShape = theme.bodyShape
                foodShape = theme.foodShape
                headColor = Color(hex: theme.headColor)
                bodyColor = Color(hex: theme.bodyColor)
                foodColor = Color(hex: theme.foodColor)
                isGradient = theme.isGradient
                headGradientEnd = Color(hex: theme.headGradientEnd)
                bodyGradientEnd = Color(hex: theme.bodyGradientEnd)
                hasGlow = theme.hasGlow
                glowColor = Color(hex: theme.glowColor)
                glowRadius = theme.glowRadius
                isEditingExisting = true
                return
            }
        }
        
        // Default built-ins or fallback state
        themeName = "我的自定义皮肤"
        headShape = "capsule"
        bodyShape = "circle"
        foodShape = "star"
        headColor = .cyan
        bodyColor = .blue
        foodColor = .orange
        isGradient = true
        headGradientEnd = .blue
        bodyGradientEnd = .purple
        hasGlow = true
        glowColor = .cyan
        glowRadius = 8.0
        isEditingExisting = false
    }
    
    private func saveThemeState() {
        let newTheme = UserTheme(
            name: themeName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "未命名皮肤" : themeName,
            headShape: headShape,
            bodyShape: bodyShape,
            foodShape: foodShape,
            headColor: headColor.toHex(),
            bodyColor: bodyColor.toHex(),
            foodColor: foodColor.toHex(),
            isGradient: isGradient,
            headGradientEnd: headGradientEnd.toHex(),
            bodyGradientEnd: bodyGradientEnd.toHex(),
            hasGlow: hasGlow,
            glowColor: glowColor.toHex(),
            glowRadius: glowRadius
        )
        
        if isEditingExisting {
            let customIdx = engine.selectedThemeIndex - 3
            if customIdx >= 0 && customIdx < engine.customThemes.count {
                engine.customThemes[customIdx] = newTheme
                // Force update engine index selections
                let currentIdx = engine.selectedThemeIndex
                engine.selectedThemeIndex = 0
                engine.selectedThemeIndex = currentIdx
                
                // Triggers saving in engine
                engine.addCustomTheme(newTheme)
                // Remove duplicated last one since addCustomTheme appends
                if let last = engine.customThemes.last, engine.customThemes.count > 1, last == newTheme {
                    engine.customThemes.removeLast()
                }
                
                // Local save
                if let data = try? JSONEncoder().encode(engine.customThemes) {
                    UserDefaults.standard.set(data, forKey: "CustomThemes")
                }
            }
        } else {
            engine.addCustomTheme(newTheme)
            // Select the newly added theme
            engine.selectedThemeIndex = engine.allThemes.count - 1
        }
    }
    
    private func deleteSelectedTheme() {
        guard isEditingExisting else { return }
        engine.deleteCustomTheme(at: engine.selectedThemeIndex)
    }
    
    private func exportSelectedTheme() {
        let allThemesList = engine.allThemes
        guard engine.selectedThemeIndex >= 0 && engine.selectedThemeIndex < allThemesList.count else { return }
        
        let themeToShare: UserTheme
        if engine.selectedThemeIndex >= 3 {
            themeToShare = engine.customThemes[engine.selectedThemeIndex - 3]
        } else {
            // Convert current built-in into UserTheme format
            themeToShare = UserTheme(
                name: allThemesList[engine.selectedThemeIndex].name,
                headShape: "capsule",
                bodyShape: "circle",
                foodShape: "circle",
                headColor: "00CCFF",
                bodyColor: "0066FF",
                foodColor: "FF3366",
                isGradient: true,
                headGradientEnd: "0066FF",
                bodyGradientEnd: "9900FF",
                hasGlow: true,
                glowColor: "00CCFF",
                glowRadius: 6.0
            )
        }
        
        if let code = themeToShare.toShareCode() {
            let pasteboard = NSPasteboard.general
            pasteboard.clearContents()
            pasteboard.setString(code, forType: .string)
            showExportToast = true
        }
    }
    
    private func importThemeFromCode() {
        if let imported = UserTheme.fromShareCode(shareCodeToImport) {
            engine.addCustomTheme(imported)
            engine.selectedThemeIndex = engine.allThemes.count - 1
            showImportPopup = false
            shareCodeToImport = ""
            showImportError = false
        } else {
            showImportError = true
        }
    }
}

// MARK: - Theme Card Preview Icon

struct ThemeCard: View {
    let theme: GameTheme
    let isSelected: Bool
    let action: () -> Void
    
    @State private var isHovered = false
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                HStack(spacing: 4) {
                    theme.segmentView(isHead: true)
                        .frame(width: 18, height: 18)
                        .cornerRadius(2)
                    theme.segmentView(isHead: false)
                        .frame(width: 18, height: 18)
                        .cornerRadius(2)
                }
                .frame(height: 22)
                
                Text(theme.name)
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(isSelected ? .cyan : (isHovered ? .primary : .secondary))
            }
            .padding(.vertical, 8)
            .padding(.horizontal, 14)
            .background(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(isSelected ? Color.cyan.opacity(0.1) : (isHovered ? Color.primary.opacity(0.06) : Color.primary.opacity(0.03)))
                    .overlay(
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .stroke(isSelected ? Color.cyan.opacity(0.7) : Color.primary.opacity(0.08), lineWidth: 1.5)
                    )
            )
        }
        .buttonStyle(.plain)
        .onHover { over in
            isHovered = over
        }
    }
}

// MARK: - Lobby: Leaderboard Page

struct LobbyLeaderboardView: View {
    @ObservedObject var engine: GameEngine
    
    var body: some View {
        VStack(spacing: 0) {
            if engine.leaderboard.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "trophy")
                        .font(.system(size: 44))
                        .foregroundColor(.secondary.opacity(0.5))
                    Text("暂无积分纪录，快让蛇蛇起舞吧！")
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                List {
                    ForEach(Array(engine.leaderboard.enumerated()), id: \.element.id) { index, record in
                        HStack(spacing: 14) {
                            // Medal design
                            MedalBadge(rank: index + 1)
                            
                            VStack(alignment: .leading, spacing: 3) {
                                Text("皮肤: \(record.skinName)")
                                    .font(.system(size: 12, weight: .bold))
                                Text(formatDate(record.date))
                                    .font(.system(size: 9))
                                    .foregroundColor(.secondary)
                            }
                            
                            Spacer()
                            
                            Text("\(record.score)")
                                .font(.system(size: 16, weight: .heavy, design: .rounded).monospacedDigit())
                                .foregroundColor(.cyan)
                        }
                        .padding(.vertical, 4)
                        .listRowInsets(EdgeInsets(top: 4, leading: 16, bottom: 4, trailing: 16))
                    }
                }
                .listStyle(.inset)
                
                // Clear high scores
                HStack {
                    Spacer()
                    Button(action: resetLeaderboard) {
                        Label("清空荣誉殿堂", systemImage: "trash")
                            .font(.system(size: 11, weight: .medium))
                            .foregroundColor(.red)
                    }
                    .buttonStyle(.bordered)
                    .tint(.red)
                    .padding(14)
                }
                .background(Color.primary.opacity(0.01))
            }
        }
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd HH:mm"
        return formatter.string(from: date)
    }
    
    private func resetLeaderboard() {
        engine.leaderboard.removeAll()
        if let path = getSavePath(), let data = try? JSONEncoder().encode(engine.leaderboard) {
            try? data.write(to: path)
        }
    }
    
    private func getSavePath() -> URL? {
        let fm = FileManager.default
        guard let appSupport = fm.urls(for: .applicationSupportDirectory, in: .userDomainMask).first else { return nil }
        let dir = appSupport.appendingPathComponent("WindowSnake")
        return dir.appendingPathComponent("leaderboard.json")
    }
}

// MARK: - Medal Badge Helper

struct MedalBadge: View {
    let rank: Int
    
    var body: some View {
        Group {
            switch rank {
            case 1:
                CircleBadge(color: .orange, text: "1", isMedal: true)
            case 2:
                CircleBadge(color: .gray, text: "2", isMedal: true)
            case 3:
                CircleBadge(color: .brown, text: "3", isMedal: true)
            default:
                CircleBadge(color: .secondary.opacity(0.3), text: "\(rank)", isMedal: false)
            }
        }
    }
}

struct CircleBadge: View {
    let color: Color
    let text: String
    let isMedal: Bool
    
    var body: some View {
        ZStack {
            if isMedal {
                Circle()
                    .fill(
                        LinearGradient(colors: [color.opacity(0.85), color], startPoint: .top, endPoint: .bottom)
                    )
                    .frame(width: 22, height: 22)
                    .shadow(color: color.opacity(0.4), radius: 3)
                
                Text(text)
                    .font(.system(size: 11, weight: .black))
                    .foregroundColor(.white)
            } else {
                Circle()
                    .fill(color)
                    .frame(width: 20, height: 20)
                
                Text(text)
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundColor(.secondary)
            }
        }
    }
}

// MARK: - Lobby: Settings Page

struct LobbySettingsView: View {
    @ObservedObject var engine: GameEngine
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Game Mechanics section
                VStack(alignment: .leading, spacing: 12) {
                    Text("核心机制").font(.system(size: 12, weight: .bold)).foregroundColor(.secondary)
                    
                    Toggle("允许蛇蛇穿墙（边界穿梭）", isOn: $engine.isWrapAroundEnabled)
                        .toggleStyle(.checkbox)
                        .font(.system(size: 12))
                    
                    Toggle("开启障碍生存模式", isOn: $engine.enableObstacles)
                        .toggleStyle(.checkbox)
                        .font(.system(size: 12))
                    
                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            Text("全局游走速度").font(.system(size: 12))
                            Spacer()
                            Text(speedLabel).font(.system(size: 10, weight: .bold)).foregroundColor(.blue)
                        }
                        
                        Slider(value: $engine.speedInterval, in: 0.02...0.3)
                            .tint(.blue)
                        
                        HStack {
                            Text("极限狂暴").font(.system(size: 9)).foregroundColor(.secondary)
                            Spacer()
                            Text("散步佛系").font(.system(size: 9)).foregroundColor(.secondary)
                        }
                    }
                }
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.primary.opacity(0.02))
                .cornerRadius(10)
                
                // Sound section
                VStack(alignment: .leading, spacing: 12) {
                    Text("声音选项").font(.system(size: 12, weight: .bold)).foregroundColor(.secondary)
                    
                    Toggle("完全静音所有音效", isOn: $engine.isMuted)
                        .toggleStyle(.checkbox)
                        .font(.system(size: 12))
                    
                    if !engine.isMuted {
                        VStack(alignment: .leading, spacing: 4) {
                            HStack {
                                Text("音效音量").font(.system(size: 12))
                                Spacer()
                                Text("\(Int(engine.soundVolume * 100))%").font(.system(size: 11, weight: .semibold))
                            }
                            
                            Slider(value: $engine.soundVolume, in: 0.0...1.0)
                                .tint(.cyan)
                        }
                    }
                }
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.primary.opacity(0.02))
                .cornerRadius(10)
                
                // Shortcut info
                VStack(alignment: .leading, spacing: 10) {
                    Text("全局快捷键（老板键）").font(.system(size: 12, weight: .bold)).foregroundColor(.secondary)
                    
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("键位控制：使用键盘「 ↑ ↓ ← → 」控制蛇的移动。")
                            Text("暂停继续：使用「 空格键 (Space) 」控制。")
                            Text("老板降临：使用「 Option + S 」瞬间将所有桌面上奔跑的蛇身和食物隐形，极速防摸鱼！")
                                .foregroundColor(.orange)
                        }
                        .font(.system(size: 11))
                        .lineSpacing(4)
                        
                        Spacer()
                    }
                }
                .padding()
                .frame(maxWidth: .infinity)
                .background(Color.primary.opacity(0.02))
                .cornerRadius(10)
                
                // Accessibility Auth Panel
                VStack(alignment: .leading, spacing: 12) {
                    Text("系统控制授权").font(.system(size: 12, weight: .bold)).foregroundColor(.secondary)
                    
                    if engine.isAccessibilityGranted {
                        VStack(alignment: .leading, spacing: 8) {
                            HStack(spacing: 8) {
                                Image(systemName: "checkmark.seal.fill")
                                    .foregroundColor(.green)
                                Text("已成功获得系统辅助功能授权，您可以全局操控游戏。")
                                    .font(.system(size: 11, weight: .bold))
                                    .foregroundColor(.green)
                            }
                            
                            Button(action: {
                                engine.checkAccessibilityPermission()
                            }) {
                                Text("重新检查权限状态")
                                    .font(.system(size: 10, weight: .bold))
                                    .foregroundColor(.secondary)
                                    .padding(.vertical, 4)
                                    .padding(.horizontal, 10)
                                    .background(Color.primary.opacity(0.05))
                                    .cornerRadius(4)
                            }
                            .buttonStyle(.plain)
                        }
                    } else {
                        VStack(alignment: .leading, spacing: 8) {
                            HStack(spacing: 8) {
                                Image(systemName: "exclamationmark.triangle.fill")
                                    .foregroundColor(.red)
                                Text("当前缺少全局辅助功能（Accessibility）授权！")
                                    .font(.system(size: 11, weight: .bold))
                                    .foregroundColor(.red)
                            }
                            Text("为了让蛇蛇在其他窗口前台时也能响应方向键，需要开启 macOS 辅助功能权限。若你是通过 swift run 启动，请给 Terminal 或当前运行的 WindowSnake 授权；正式版建议从 WindowSnake.app 启动。")
                                .font(.system(size: 10))
                                .foregroundColor(.secondary)
                                .lineSpacing(3)
                            
                            Text("💡 提示：如果您不想开启系统全局权限，也可以选择不授权。只需保持此大厅窗口在前台激活状态，同样可以使用方向键正常游戏。若系统列表中没有本软件，可尝试重新点击下方授权按钮，或者手动拖动 App 到系统辅助功能列表中。授权后若依然提示未开启，点击「手动重新检查权限」或尝试退出 App 后重新打开。")
                                .font(.system(size: 9.5))
                                .foregroundColor(.orange)
                                .lineSpacing(2)
                            
                            HStack(spacing: 12) {
                                Button(action: {
                                    engine.requestAccessibilityPermission()
                                }) {
                                    Text("立即申请并打开隐私设置")
                                        .font(.system(size: 11, weight: .bold))
                                        .foregroundColor(.white)
                                        .padding(.vertical, 6)
                                        .padding(.horizontal, 14)
                                        .background(Color.blue)
                                        .cornerRadius(6)
                                }
                                .buttonStyle(.plain)
                                
                                Button(action: {
                                    engine.checkAccessibilityPermission()
                                }) {
                                    Text("手动重新检查权限")
                                        .font(.system(size: 11, weight: .bold))
                                        .foregroundColor(.primary)
                                        .padding(.vertical, 6)
                                        .padding(.horizontal, 14)
                                        .background(Color.primary.opacity(0.1))
                                        .cornerRadius(6)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.primary.opacity(0.02))
                .cornerRadius(10)
            }
            .padding(20)
        }
    }
    
    private var speedLabel: String {
        let speed = 1.0 / engine.speedInterval
        if speed > 25 { return "极限狂暴" }
        if speed > 15 { return "快速敏捷" }
        if speed > 8 { return "普通中速" }
        return "散步佛系"
    }
}

// MARK: - Lobby: About Page

struct LobbyAboutView: View {
    @State private var isHovered = false
    
    var body: some View {
        VStack(spacing: 16) {
            Spacer()
            
            Image(systemName: "waveform.path")
                .font(.system(size: 64, weight: .bold))
                .foregroundColor(.cyan)
                .shadow(color: .cyan.opacity(0.6), radius: 10)
            
            VStack(spacing: 4) {
                Text("Window Snake")
                    .font(.system(size: 24, weight: .black, design: .rounded))
                Text("v1.1.1")
                    .font(.system(.subheadline, design: .monospaced))
                    .foregroundColor(.secondary)
            }
            
            Text("这是一个基于纯原生 Swift 和 AppKit 构建的 macOS 桌面贪吃蛇游戏。它将每节蛇身作为一个独立的无边框毛玻璃 `NSWindow` 分布在您的桌面背景上。您可以一边看代码、写文档，一边控制这条不抢焦点的蛇在桌面上狂奔。")
                .font(.system(size: 11))
                .foregroundColor(.secondary)
                .lineSpacing(4)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
            
            Spacer()
            
            Divider().opacity(0.2)
            
            Text("开发及设计：Gemini Antigravity")
                .font(.system(size: 9))
                .foregroundColor(.secondary)
                .padding(.bottom, 20)
        }
    }
}
