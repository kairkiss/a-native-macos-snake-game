import Cocoa
import SwiftUI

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
