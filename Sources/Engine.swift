import Cocoa
import Combine
import SwiftUI

class GameEngine: ObservableObject {
    // MARK: - Published Properties
    @Published var state: GameState = .ready
    @Published var score: Int = 0
    @Published var speedInterval: TimeInterval = 0.1 {
        didSet {
            saveSettings()
            if state == .running {
                startTimer() // Apply new speed immediately
            }
        }
    }
    @Published var selectedThemeIndex: Int = 1 {
        didSet {
            saveSettings()
        }
    }
    @Published var leaderboard: [ScoreRecord] = []
    @Published var customThemes: [UserTheme] = []
    
    // Settings
    @Published var isWrapAroundEnabled: Bool = true {
        didSet { saveSettings() }
    }
    @Published var enableObstacles: Bool = false {
        didSet { saveSettings() }
    }
    @Published var soundVolume: Double = 0.5 {
        didSet {
            AudioManager.shared.volume = soundVolume
            saveSettings()
        }
    }
    @Published var isMuted: Bool = false {
        didSet {
            AudioManager.shared.isMuted = isMuted
            saveSettings()
        }
    }
    
    // Status
    @Published var isAccessibilityGranted: Bool = false
    @Published var isHiddenByBossKey: Bool = false
    
    // MARK: - Themes list
    var allThemes: [GameTheme] {
        var list: [GameTheme] = [ClassicTerminalTheme(), CyberpunkTheme(), PrismTheme()]
        for userTheme in customThemes {
            list.append(DynamicGameTheme(userTheme: userTheme))
        }
        return list
    }
    
    var currentTheme: GameTheme {
        let list = allThemes
        if selectedThemeIndex >= 0 && selectedThemeIndex < list.count {
            return list[selectedThemeIndex]
        }
        return list.first ?? CyberpunkTheme()
    }
    
    // MARK: - Game States
    private var snake: [Point] = []
    private var windows: [GameWindow] = []
    private var food: Point = Point(x: 0, y: 0)
    private var foodWindow: GameWindow?
    private var obstacles: [Point] = []
    private var obstacleWindows: [GameWindow] = []
    
    private var direction: Direction = .right
    private var nextDirection: Direction = .right
    private var timer: Timer?
    
    private var screenBounds: NSRect = .zero
    private var gridCols: Int = 0
    private var gridRows: Int = 0
    
    private var permissionTimer: Timer?
    
    // MARK: - Init
    init() {
        checkAccessibilityPermission()
        loadLeaderboard()
        loadCustomThemes()
        loadSettings()
        updateScreenInfo()
        
        startPermissionPolling()
        
        // Listen for screen resolution / parameter changes
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(screenParametersChanged),
            name: NSApplication.didChangeScreenParametersNotification,
            object: nil
        )
    }
    
    deinit {
        stopPermissionPolling()
        NotificationCenter.default.removeObserver(self)
    }
    
    // MARK: - Screen Handling
    @objc private func screenParametersChanged() {
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            if self.state == .running {
                self.pauseGame()
            }
            self.updateScreenInfo()
        }
    }
    
    func updateScreenInfo() {
        // Constrain snake to main screen for robust, predictable coordinate behavior
        let screen = NSScreen.main ?? NSScreen.screens.first
        if let actualScreen = screen {
            screenBounds = actualScreen.frame
        } else {
            screenBounds = NSRect(x: 0, y: 0, width: 1920, height: 1080)
        }
        gridCols = max(Int(screenBounds.width / gridSize), 5)
        gridRows = max(Int(screenBounds.height / gridSize), 5)
    }
    
    // MARK: - Accessibility Permission
    func checkAccessibilityPermission() {
        let currentTrusted = AXIsProcessTrusted()
        if currentTrusted != isAccessibilityGranted {
            DispatchQueue.main.async { [weak self] in
                guard let self = self else { return }
                self.isAccessibilityGranted = currentTrusted
                if currentTrusted {
                    NotificationCenter.default.post(name: NSNotification.Name("AccessibilityPermissionGranted"), object: nil)
                } else {
                    NotificationCenter.default.post(name: NSNotification.Name("AccessibilityPermissionRevoked"), object: nil)
                }
            }
        }
    }
    
    func requestAccessibilityPermission() {
        let options = [
            kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true
        ] as CFDictionary
        _ = AXIsProcessTrustedWithOptions(options)
        
        startPermissionPolling()
        
        let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility")!
        NSWorkspace.shared.open(url)
    }
    
    func startPermissionPolling() {
        guard permissionTimer == nil else { return }
        permissionTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            self?.checkAccessibilityPermission()
        }
    }
    
    func stopPermissionPolling() {
        permissionTimer?.invalidate()
        permissionTimer = nil
    }
    
    // MARK: - Boss Key
    func toggleBossKey() {
        guard state == .running || state == .paused else { return }
        isHiddenByBossKey.toggle()
        
        let targetAlpha: CGFloat = isHiddenByBossKey ? 0.0 : 1.0
        
        NSAnimationContext.runAnimationGroup { context in
            context.duration = 0.2
            windows.forEach { $0.animator().alphaValue = targetAlpha }
            foodWindow?.animator().alphaValue = targetAlpha
            obstacleWindows.forEach { $0.animator().alphaValue = targetAlpha }
        }
    }
    
    // MARK: - Game Loop control
    func startGame() {
        isHiddenByBossKey = false
        resetGameLogic()
        state = .running
        startTimer()
    }
    
    func pauseGame() {
        state = .paused
        timer?.invalidate()
    }
    
    func resumeGame() {
        isHiddenByBossKey = false
        state = .running
        startTimer()
    }
    
    func cleanupGameWindows() {
        timer?.invalidate()
        timer = nil
        
        windows.forEach { $0.close() }
        windows.removeAll()
        
        foodWindow?.close()
        foodWindow = nil
        
        obstacleWindows.forEach { $0.close() }
        obstacleWindows.removeAll()
        
        snake.removeAll()
        obstacles.removeAll()
        
        isHiddenByBossKey = false
    }
    
    func stopGame() {
        cleanupGameWindows()
        state = .ready
        score = 0
    }
    
    func resetGameLogic() {
        cleanupGameWindows()
        
        score = 0
        updateScreenInfo()
        
        let startX = gridCols / 2
        let startY = gridRows / 2
        snake = [
            Point(x: startX, y: startY),
            Point(x: startX - 1, y: startY),
            Point(x: startX - 2, y: startY)
        ]
        direction = .right
        nextDirection = .right
        
        // Create segment windows
        for (index, point) in snake.enumerated() {
            let win = GameWindow(
                view: currentTheme.segmentView(isHead: index == 0),
                background: currentTheme.backgroundColor
            )
            win.setFrameOrigin(pointToCGpoint(point))
            win.orderFront(nil)
            windows.append(win)
        }
        
        // Spawn obstacles first so food doesn't overlay obstacles
        spawnObstacles()
        spawnFood()
    }
    
    private func startTimer() {
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: speedInterval, repeats: true) { [weak self] _ in
            DispatchQueue.main.async { self?.update() }
        }
    }
    
    // MARK: - Spawns
    private func spawnFood() {
        var newFood = Point(x: Int.random(in: 0..<gridCols), y: Int.random(in: 0..<gridRows))
        
        // Ensure food does not spawn inside the snake or on top of obstacles
        var attempts = 0
        while (snake.contains(newFood) || obstacles.contains(newFood)) && attempts < 500 {
            newFood = Point(x: Int.random(in: 0..<gridCols), y: Int.random(in: 0..<gridRows))
            attempts += 1
        }
        
        if attempts >= 500 {
            endGame()
            return
        }
        
        food = newFood
        if foodWindow == nil {
            foodWindow = GameWindow(view: currentTheme.foodView(), background: currentTheme.backgroundColor)
        }
        
        foodWindow?.setFrameOrigin(pointToCGpoint(food))
        foodWindow?.alphaValue = isHiddenByBossKey ? 0.0 : 1.0
        foodWindow?.orderFront(nil)
    }
    
    private func spawnObstacles() {
        guard enableObstacles else { return }
        
        let count = 6
        var attempts = 0
        while obstacles.count < count && attempts < 100 {
            attempts += 1
            let obs = Point(x: Int.random(in: 0..<gridCols), y: Int.random(in: 0..<gridRows))
            
            // Do not spawn on the snake's initial path, or right in front of it
            let safeDistance = 4
            let startX = gridCols / 2
            let startY = gridRows / 2
            let isNearSpawn = abs(obs.x - startX) < safeDistance && abs(obs.y - startY) < safeDistance
            
            if !snake.contains(obs) && !isNearSpawn {
                obstacles.append(obs)
                let win = GameWindow(view: AnyView(ObstacleView()), background: .clear)
                win.setFrameOrigin(pointToCGpoint(obs))
                win.alphaValue = isHiddenByBossKey ? 0.0 : 1.0
                win.orderFront(nil)
                obstacleWindows.append(win)
            }
        }
    }
    
    // MARK: - Movement Controls
    func changeDirection(_ dir: Direction) {
        if state == .running && dir != direction.opposite {
            nextDirection = dir
            AudioManager.shared.playTurnSound()
        }
    }
    
    private func update() {
        guard state == .running && !isHiddenByBossKey else { return }
        
        direction = nextDirection
        var head = snake[0]
        
        switch direction {
        case .up: head.y += 1
        case .down: head.y -= 1
        case .left: head.x -= 1
        case .right: head.x += 1
        }
        
        // Boundary check
        if isWrapAroundEnabled {
            if head.x < 0 { head.x = gridCols - 1 } else if head.x >= gridCols { head.x = 0 }
            if head.y < 0 { head.y = gridRows - 1 } else if head.y >= gridRows { head.y = 0 }
        } else {
            if head.x < 0 || head.x >= gridCols || head.y < 0 || head.y >= gridRows {
                endGame()
                return
            }
        }
        
        // Self Collision
        if snake.contains(head) {
            endGame()
            return
        }
        
        // Obstacle Collision
        if obstacles.contains(head) {
            endGame()
            return
        }
        
        snake.insert(head, at: 0)
        
        // Check food
        if head == food {
            AudioManager.shared.playEatSound()
            score += 10
            spawnFood()
            
            // Add new window segment
            let newWin = GameWindow(
                view: currentTheme.segmentView(isHead: false),
                background: currentTheme.backgroundColor
            )
            newWin.setFrameOrigin(pointToCGpoint(snake.last!))
            newWin.orderFront(nil)
            windows.append(newWin)
        } else {
            snake.removeLast()
        }
        
        // Animate segment windows
        NSAnimationContext.runAnimationGroup { context in
            context.duration = speedInterval
            context.timingFunction = CAMediaTimingFunction(name: .linear)
            for (index, point) in snake.enumerated() {
                let win = windows[index]
                let target = pointToCGpoint(point)
                
                // Disable animation during screen wrapping to avoid cross-screen sliding
                if max(abs(win.frame.origin.x - target.x), abs(win.frame.origin.y - target.y)) > gridSize * 1.5 {
                    win.setFrameOrigin(target)
                } else {
                    win.animator().setFrameOrigin(target)
                }
            }
        }
    }
    
    private func endGame() {
        AudioManager.shared.playGameOverSound()
        state = .gameOver
        timer?.invalidate()
        
        NSAnimationContext.runAnimationGroup { context in
            context.duration = 0.8
            windows.forEach { $0.animator().alphaValue = 0 }
            foodWindow?.animator().alphaValue = 0
            obstacleWindows.forEach { $0.animator().alphaValue = 0 }
        } completionHandler: { [weak self] in
            self?.cleanupGameWindows()
        }
        
        saveScore()
    }
    
    private func pointToCGpoint(_ p: Point) -> CGPoint {
        return CGPoint(
            x: screenBounds.origin.x + CGFloat(p.x) * gridSize,
            y: screenBounds.origin.y + CGFloat(p.y) * gridSize
        )
    }
    
    // MARK: - Persistence (Leaderboard, Themes, Settings)
    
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
    
    // Custom Themes
    func addCustomTheme(_ theme: UserTheme) {
        customThemes.append(theme)
        saveCustomThemes()
    }
    
    func deleteCustomTheme(at index: Int) {
        // Offset by 3 (first 3 are built-ins)
        let customIdx = index - 3
        if customIdx >= 0 && customIdx < customThemes.count {
            customThemes.remove(at: customIdx)
            saveCustomThemes()
            if selectedThemeIndex >= allThemes.count {
                selectedThemeIndex = 0
            }
        }
    }
    
    private func saveCustomThemes() {
        if let data = try? JSONEncoder().encode(customThemes) {
            UserDefaults.standard.set(data, forKey: "CustomThemes")
        }
    }
    
    private func loadCustomThemes() {
        if let data = UserDefaults.standard.data(forKey: "CustomThemes"),
           let list = try? JSONDecoder().decode([UserTheme].self, from: data) {
            customThemes = list
        }
    }
    
    // App Settings
    private func saveSettings() {
        UserDefaults.standard.set(isWrapAroundEnabled, forKey: "isWrapAroundEnabled")
        UserDefaults.standard.set(enableObstacles, forKey: "enableObstacles")
        UserDefaults.standard.set(soundVolume, forKey: "soundVolume")
        UserDefaults.standard.set(isMuted, forKey: "isMuted")
        UserDefaults.standard.set(speedInterval, forKey: "speedInterval")
        UserDefaults.standard.set(selectedThemeIndex, forKey: "selectedThemeIndex")
    }
    
    private func loadSettings() {
        isWrapAroundEnabled = UserDefaults.standard.object(forKey: "isWrapAroundEnabled") as? Bool ?? true
        enableObstacles = UserDefaults.standard.object(forKey: "enableObstacles") as? Bool ?? false
        soundVolume = UserDefaults.standard.object(forKey: "soundVolume") as? Double ?? 0.5
        isMuted = UserDefaults.standard.object(forKey: "isMuted") as? Bool ?? false
        
        speedInterval = UserDefaults.standard.object(forKey: "speedInterval") as? TimeInterval ?? 0.1
        let loadedThemeIndex = UserDefaults.standard.integer(forKey: "selectedThemeIndex")
        
        let themeCount = allThemes.count
        if loadedThemeIndex >= 0 && loadedThemeIndex < themeCount {
            selectedThemeIndex = loadedThemeIndex
        } else {
            selectedThemeIndex = 1
        }
        
        // Sync to AudioManager
        AudioManager.shared.volume = soundVolume
        AudioManager.shared.isMuted = isMuted
    }
}
