import Foundation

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
