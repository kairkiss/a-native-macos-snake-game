import Cocoa
import SwiftUI
import Combine
import QuartzCore

// MARK: - Constants & Models

let gridSize: CGFloat = 30.0

enum Direction {
    case up, down, left, right
    var opposite: Direction {
        switch self {
        case .up: return .down
        case .down: return .up
        case .left: return .right
        case .right: return .left
        }
    }
}

struct Point: Equatable, Codable {
    var x: Int
    var y: Int
}

enum GameState {
    case ready, running, paused, gameOver
}

struct ScoreRecord: Codable, Identifiable {
    var id = UUID()
    let date: Date
    let score: Int
    let skinName: String
}

// MARK: - Theme Engine (Skin System)

protocol GameTheme {
    var name: String { get }
    func segmentView(isHead: Bool) -> AnyView
    func foodView() -> AnyView
    var backgroundColor: NSColor { get }
}

struct ClassicTerminalTheme: GameTheme {
    let name = "经典终端"
    func segmentView(isHead: Bool) -> AnyView {
        AnyView(
            Rectangle()
                .fill(Color.black)
                .overlay(Rectangle().stroke(Color.green, lineWidth: 2))
                .overlay(isHead ? Color.green.opacity(0.3) : Color.clear)
        )
    }
    func foodView() -> AnyView {
        AnyView(Rectangle().fill(Color.green).padding(4))
    }
    var backgroundColor: NSColor = .black
}

struct CyberpunkTheme: GameTheme {
    let name = "赛博霓虹"
    func segmentView(isHead: Bool) -> AnyView {
        AnyView(
            RoundedRectangle(cornerRadius: 6)
                .fill(isHead ? Color.blue.opacity(0.7) : Color.purple.opacity(0.5))
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 6))
                .overlay(
                    RoundedRectangle(cornerRadius: 6)
                        .stroke(isHead ? Color.cyan : Color.pink, lineWidth: 2)
                        .shadow(color: isHead ? .cyan : .pink, radius: 5)
                )
        )
    }
    func foodView() -> AnyView {
        AnyView(BreathingFoodView(color: .pink))
    }
    var backgroundColor: NSColor = .clear
}

struct PrismTheme: GameTheme {
    let name = "光电折射"
    func segmentView(isHead: Bool) -> AnyView {
        AnyView(
            ZStack {
                VisualEffectView(material: .hudWindow, blendingMode: .withinWindow)
                    .clipShape(Circle())
                Circle()
                    .stroke(LinearGradient(colors: [.white.opacity(0.8), .clear], startPoint: .topLeading, endPoint: .bottomTrailing), lineWidth: 1)
            }
        )
    }
    func foodView() -> AnyView {
        AnyView(BreathingFoodView(color: .white))
    }
    var backgroundColor: NSColor = .clear
}

// MARK: - Specialized Components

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

// MARK: - Game Engine

class GameEngine: ObservableObject {
    @Published var state: GameState = .ready
    @Published var score: Int = 0
    @Published var speedInterval: TimeInterval = 0.1 {
        didSet {
            if state == .running {
                startTimer() // 立即应用新速度
            }
        }
    }
    @Published var selectedThemeIndex: Int = 1
    @Published var leaderboard: [ScoreRecord] = []
    
    let themes: [GameTheme] = [ClassicTerminalTheme(), CyberpunkTheme(), PrismTheme()]
    var currentTheme: GameTheme { themes[selectedThemeIndex] }
    
    private var snake: [Point] = []
    private var windows: [GameWindow] = []
    private var food: Point = Point(x: 0, y: 0)
    private var foodWindow: GameWindow?
    private var direction: Direction = .right
    private var nextDirection: Direction = .right
    private var timer: Timer?
    
    private var screenBounds: NSRect = .zero
    private var gridCols: Int = 0
    private var gridRows: Int = 0
    
    init() {
        updateScreenInfo()
        loadLeaderboard()
    }
    
    func updateScreenInfo() {
        if let screen = NSScreen.main {
            screenBounds = screen.frame
            gridCols = Int(screenBounds.width / gridSize)
            gridRows = Int(screenBounds.height / gridSize)
        }
    }
    
    func startGame() {
        resetGameLogic()
        state = .running
        startTimer()
    }
    
    func pauseGame() {
        state = .paused
        timer?.invalidate()
    }
    
    func resumeGame() {
        state = .running
        startTimer()
    }
    
    func resetGameLogic() {
        timer?.invalidate()
        windows.forEach { $0.close() }
        windows.removeAll()
        foodWindow?.close()
        foodWindow = nil
        
        score = 0
        let startX = gridCols / 2
        let startY = gridRows / 2
        snake = [Point(x: startX, y: startY), Point(x: startX - 1, y: startY), Point(x: startX - 2, y: startY)]
        direction = .right
        nextDirection = .right
        
        for (index, point) in snake.enumerated() {
            let win = GameWindow(view: currentTheme.segmentView(isHead: index == 0), background: currentTheme.backgroundColor)
            win.setFrameOrigin(pointToCGpoint(point))
            win.orderFront(nil)
            windows.append(win)
        }
        spawnFood()
    }
    
    private func startTimer() {
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: speedInterval, repeats: true) { [weak self] _ in
            DispatchQueue.main.async { self?.update() }
        }
    }
    
    private func spawnFood() {
        var newFood = Point(x: Int.random(in: 0..<gridCols), y: Int.random(in: 0..<gridRows))
        while snake.contains(newFood) {
            newFood = Point(x: Int.random(in: 0..<gridCols), y: Int.random(in: 0..<gridRows))
        }
        food = newFood
        if foodWindow == nil {
            foodWindow = GameWindow(view: currentTheme.foodView(), background: currentTheme.backgroundColor)
        }
        foodWindow?.setFrameOrigin(pointToCGpoint(food))
        foodWindow?.orderFront(nil)
    }
    
    func changeDirection(_ dir: Direction) {
        if state == .running && dir != direction.opposite {
            nextDirection = dir
        }
    }
    
    private func update() {
        guard state == .running else { return }
        direction = nextDirection
        var head = snake[0]
        switch direction {
        case .up: head.y += 1
        case .down: head.y -= 1
        case .left: head.x -= 1
        case .right: head.x += 1
        }
        
        if head.x < 0 { head.x = gridCols - 1 } else if head.x >= gridCols { head.x = 0 }
        if head.y < 0 { head.y = gridRows - 1 } else if head.y >= gridRows { head.y = 0 }
        
        if snake.contains(head) {
            endGame()
            return
        }
        
        snake.insert(head, at: 0)
        if head == food {
            score += 10
            spawnFood()
            let newWin = GameWindow(view: currentTheme.segmentView(isHead: false), background: currentTheme.backgroundColor)
            newWin.setFrameOrigin(pointToCGpoint(snake.last!))
            newWin.orderFront(nil)
            windows.append(newWin)
        } else {
            snake.removeLast()
        }
        
        NSAnimationContext.runAnimationGroup { context in
            context.duration = speedInterval
            context.timingFunction = CAMediaTimingFunction(name: .linear)
            for (index, point) in snake.enumerated() {
                let win = windows[index]
                let target = pointToCGpoint(point)
                if max(abs(win.frame.origin.x - target.x), abs(win.frame.origin.y - target.y)) > gridSize * 1.5 {
                    win.setFrameOrigin(target)
                } else {
                    win.animator().setFrameOrigin(target)
                }
            }
        }
    }
    
    private func endGame() {
        state = .gameOver
        timer?.invalidate()
        
        NSAnimationContext.runAnimationGroup { context in
            context.duration = 1.0
            windows.forEach { $0.animator().alphaValue = 0 }
            foodWindow?.animator().alphaValue = 0
        } completionHandler: {
            self.windows.forEach { $0.close() }
            self.windows.removeAll()
            self.foodWindow?.close()
            self.foodWindow = nil
        }
        
        saveScore()
    }
    
    private func pointToCGpoint(_ p: Point) -> CGPoint {
        return CGPoint(x: CGFloat(p.x) * gridSize, y: CGFloat(p.y) * gridSize)
    }
    
    // MARK: - Persistence
    
    private func getSavePath() -> URL? {
        let fm = FileManager.default
        guard let appSupport = fm.urls(for: .applicationSupportDirectory, in: .userDomainMask).first else { return nil }
        let dir = appSupport.appendingPathComponent("WindowSnake")
        try? fm.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir.appendingPathComponent("leaderboard.json")
    }
    
    private func saveScore() {
        let record = ScoreRecord(date: Date(), score: score, skinName: currentTheme.name)
        leaderboard.append(record)
        leaderboard.sort { $0.score > $1.score }
        if leaderboard.count > 10 { leaderboard = Array(leaderboard.prefix(10)) }
        
        if let path = getSavePath(), let data = try? JSONEncoder().encode(leaderboard) {
            try? data.write(to: path)
        }
    }
    
    private func loadLeaderboard() {
        if let path = getSavePath(), let data = try? Data(contentsOf: path),
           let list = try? JSONDecoder().decode([ScoreRecord].self, from: data) {
            leaderboard = list
        }
    }
}

// MARK: - UI Views

struct MainControlView: View {
    @ObservedObject var engine: GameEngine
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Text("Window Snake")
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                Spacer()
                if engine.state == .running {
                    Text("Score: \(engine.score)")
                        .monospacedDigit()
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(Color.blue.opacity(0.2))
                        .cornerRadius(8)
                }
            }
            .padding()
            
            Divider().opacity(0.3)
            
            if engine.state == .ready || engine.state == .gameOver {
                startScreen
            } else {
                inGameScreen
            }
        }
        .frame(width: 320)
        .background(VisualEffectView(material: .sidebar, blendingMode: .behindWindow))
    }
    
    var startScreen: some View {
        ScrollView {
            VStack(spacing: 20) {
                if engine.state == .gameOver {
                    VStack(spacing: 8) {
                        Text("Game Over")
                            .font(.title.bold())
                            .foregroundColor(.red)
                        Text("Final Score: \(engine.score)")
                            .font(.headline)
                    }
                    .padding()
                    .background(Color.red.opacity(0.1))
                    .cornerRadius(12)
                }
                
                GroupBox(label: Label("游戏控制", systemImage: "gamecontroller")) {
                    Button(action: { engine.startGame() }) {
                        Text(engine.state == .gameOver ? "重新开始" : "开始游走")
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 8)
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
                }
                
                GroupBox(label: Label("皮肤选择", systemImage: "paintpalette")) {
                    Picker("", selection: $engine.selectedThemeIndex) {
                        ForEach(0..<engine.themes.count, id: \.self) { i in
                            Text(engine.themes[i].name).tag(i)
                        }
                    }
                    .pickerStyle(.segmented)
                }
                
                GroupBox(label: Label("排行榜 (Top 10)", systemImage: "list.number")) {
                    if engine.leaderboard.isEmpty {
                        Text("暂无记录").foregroundColor(.secondary).padding()
                    } else {
                        VStack(spacing: 6) {
                            ForEach(engine.leaderboard) { record in
                                HStack {
                                    Text(record.skinName).font(.caption)
                                    Spacer()
                                    Text("\(record.score)").bold()
                                }
                                .padding(.vertical, 2)
                            }
                        }
                    }
                }
            }
            .padding()
        }
    }
    
    var inGameScreen: some View {
        VStack(spacing: 20) {
            HStack(spacing: 20) {
                Button(action: { engine.state == .paused ? engine.resumeGame() : engine.pauseGame() }) {
                    Label(engine.state == .paused ? "继续" : "暂停", systemImage: engine.state == .paused ? "play.fill" : "pause.fill")
                        .frame(maxWidth: .infinity)
                }
                Button(action: { engine.state = .gameOver; engine.resetGameLogic() }) {
                    Label("终止", systemImage: "stop.fill")
                        .frame(maxWidth: .infinity)
                }
            }
            .controlSize(.large)
            
            VStack(alignment: .leading, spacing: 5) {
                HStack {
                    Text("移动速度")
                    Spacer()
                    Text(speedLabel)
                        .font(.caption.monospacedDigit())
                        .foregroundColor(.blue)
                }
                .font(.caption)
                .foregroundColor(.secondary)
                
                Slider(value: $engine.speedInterval, in: 0.02...0.4)
                
                HStack {
                    Text("狂暴").font(.system(size: 9))
                    Spacer()
                    Text("佛系").font(.system(size: 9))
                }
                .foregroundColor(.secondary)
            }
        }
        .padding()
    }
    
    private var speedLabel: String {
        let speed = 1.0 / engine.speedInterval
        if speed > 25 { return "极速 (Insane)" }
        if speed > 15 { return "快速" }
        if speed > 8 { return "中速" }
        return "慢速"
    }
}

// MARK: - Window Management

class GameWindow: NSWindow {
    init(view: AnyView, background: NSColor = .clear) {
        super.init(contentRect: NSRect(x: 0, y: 0, width: gridSize, height: gridSize),
                   styleMask: .borderless,
                   backing: .buffered,
                   defer: false)
        self.isOpaque = background != .clear
        self.backgroundColor = background
        self.level = .screenSaver
        self.ignoresMouseEvents = true
        self.collectionBehavior = [.canJoinAllSpaces, .stationary, .ignoresCycle]
        self.contentView = NSHostingView(rootView: view)
    }
}

class ControlPanelWindow: NSPanel {
    init(view: AnyView) {
        super.init(contentRect: NSRect(x: 0, y: 0, width: 320, height: 480),
                   styleMask: [.nonactivatingPanel, .titled, .fullSizeContentView, .closable],
                   backing: .buffered,
                   defer: false)
        self.isMovableByWindowBackground = true
        self.titleVisibility = .hidden
        self.titlebarAppearsTransparent = true
        self.level = .floating
        self.isFloatingPanel = true
        self.contentView = NSHostingView(rootView: view)
        self.center()
    }
}

// MARK: - App Delegate

class AppDelegate: NSObject, NSApplicationDelegate {
    var statusItem: NSStatusItem?
    var engine: GameEngine!
    var controlWindow: ControlPanelWindow!
    var eventMonitor: Any?
    
    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)
        
        engine = GameEngine()
        
        let contentView = MainControlView(engine: engine)
        controlWindow = ControlPanelWindow(view: AnyView(contentView))
        controlWindow.orderFront(nil)
        
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        if let button = statusItem?.button {
            button.image = NSImage(systemSymbolName: "waveform.path", accessibilityDescription: "Window Snake")
            button.action = #selector(toggleControlPanel)
        }
        
        setupKeyMonitors()
    }
    
    @objc func toggleControlPanel() {
        if controlWindow.isVisible {
            controlWindow.orderOut(nil)
        } else {
            controlWindow.makeKeyAndOrderFront(nil)
            NSApp.activate(ignoringOtherApps: true)
        }
    }
    
    private func setupKeyMonitors() {
        eventMonitor = NSEvent.addGlobalMonitorForEvents(matching: .keyDown) { [weak self] event in
            self?.handleKeyEvent(event)
        }
        NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
            self?.handleKeyEvent(event)
            return event
        }
    }
    
    private func handleKeyEvent(_ event: NSEvent) {
        switch event.keyCode {
        case 126: engine.changeDirection(.up)
        case 125: engine.changeDirection(.down)
        case 123: engine.changeDirection(.left)
        case 124: engine.changeDirection(.right)
        case 49: // Space
            if engine.state == .running { engine.pauseGame() }
            else if engine.state == .paused { engine.resumeGame() }
        default: break
        }
    }
}

// MARK: - Main Entry

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.run()
