import Cocoa
import SwiftUI

// MARK: - Color Hex Extension

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
    
    func toHex() -> String {
        guard let nsColor = NSColor(self).usingColorSpace(.deviceRGB) else {
            return "0088FF"
        }
        let r = Float(nsColor.redComponent)
        let g = Float(nsColor.greenComponent)
        let b = Float(nsColor.blueComponent)
        return String(format: "%02lX%02lX%02lX", lroundf(r * 255), lroundf(g * 255), lroundf(b * 255))
    }
}

// MARK: - UserTheme Model

struct UserTheme: Codable, Identifiable, Equatable {
    var id = UUID()
    var name: String
    var headShape: String // "circle", "square", "capsule", "neon"
    var bodyShape: String // "circle", "square", "capsule", "neon"
    var foodShape: String // "circle", "star", "sparkle", "heart"
    
    var headColor: String // Hex
    var bodyColor: String // Hex
    var foodColor: String // Hex
    
    var isGradient: Bool
    var headGradientEnd: String // Hex
    var bodyGradientEnd: String // Hex
    
    var hasGlow: Bool
    var glowColor: String // Hex
    var glowRadius: Double
    
    static var defaultCustom: UserTheme {
        UserTheme(
            name: "我的自定义皮肤",
            headShape: "capsule",
            bodyShape: "circle",
            foodShape: "star",
            headColor: "FF5050",
            bodyColor: "FF9900",
            foodColor: "FFD700",
            isGradient: true,
            headGradientEnd: "FF007F",
            bodyGradientEnd: "FF5050",
            hasGlow: true,
            glowColor: "FF3366",
            glowRadius: 8.0
        )
    }
    
    // MARK: - Share Code Encoding / Decoding
    
    func toShareCode() -> String? {
        guard let data = try? JSONEncoder().encode(self) else { return nil }
        return data.base64EncodedString()
    }
    
    static func fromShareCode(_ code: String) -> UserTheme? {
        guard let data = Data(base64Encoded: code.trimmingCharacters(in: .whitespacesAndNewlines)) else { return nil }
        return try? JSONDecoder().decode(UserTheme.self, from: data)
    }
}

// MARK: - GameTheme Wrapper for UserTheme

struct DynamicGameTheme: GameTheme {
    let userTheme: UserTheme
    
    var name: String {
        userTheme.name
    }
    
    var backgroundColor: NSColor {
        .clear
    }
    
    func segmentView(isHead: Bool) -> AnyView {
        let shapeName = isHead ? userTheme.headShape : userTheme.bodyShape
        let mainHex = isHead ? userTheme.headColor : userTheme.bodyColor
        let endHex = isHead ? userTheme.headGradientEnd : userTheme.bodyGradientEnd
        
        let primaryColor = Color(hex: mainHex)
        let secondaryColor = Color(hex: endHex)
        
        // Shape Base
        let shapeView: AnyView
        switch shapeName {
        case "circle":
            if userTheme.isGradient {
                shapeView = AnyView(Circle().fill(LinearGradient(colors: [primaryColor, secondaryColor], startPoint: .topLeading, endPoint: .bottomTrailing)))
            } else {
                shapeView = AnyView(Circle().fill(primaryColor))
            }
        case "square":
            if userTheme.isGradient {
                shapeView = AnyView(Rectangle().fill(LinearGradient(colors: [primaryColor, secondaryColor], startPoint: .topLeading, endPoint: .bottomTrailing)))
            } else {
                shapeView = AnyView(Rectangle().fill(primaryColor))
            }
        case "capsule":
            if userTheme.isGradient {
                shapeView = AnyView(RoundedRectangle(cornerRadius: 8, style: .continuous).fill(LinearGradient(colors: [primaryColor, secondaryColor], startPoint: .topLeading, endPoint: .bottomTrailing)))
            } else {
                shapeView = AnyView(RoundedRectangle(cornerRadius: 8, style: .continuous).fill(primaryColor))
            }
        case "neon":
            // Transparent center with glowing borders
            shapeView = AnyView(
                RoundedRectangle(cornerRadius: 6, style: .continuous)
                    .fill(primaryColor.opacity(0.3))
                    .overlay(
                        RoundedRectangle(cornerRadius: 6, style: .continuous)
                            .stroke(primaryColor, lineWidth: 2)
                    )
            )
        default:
            if userTheme.isGradient {
                shapeView = AnyView(Circle().fill(LinearGradient(colors: [primaryColor, secondaryColor], startPoint: .topLeading, endPoint: .bottomTrailing)))
            } else {
                shapeView = AnyView(Circle().fill(primaryColor))
            }
        }
        
        // Glow Effect
        if userTheme.hasGlow {
            return AnyView(
                shapeView
                    .shadow(color: Color(hex: userTheme.glowColor).opacity(0.8), radius: CGFloat(userTheme.glowRadius))
            )
        }
        
        return shapeView
    }
    
    func foodView() -> AnyView {
        let color = Color(hex: userTheme.foodColor)
        return AnyView(DynamicFoodView(shape: userTheme.foodShape, color: color, glowColor: Color(hex: userTheme.glowColor), hasGlow: userTheme.hasGlow, glowRadius: userTheme.glowRadius))
    }
}

// MARK: - Dynamic Food View

struct DynamicFoodView: View {
    let shape: String
    let color: Color
    let glowColor: Color
    let hasGlow: Bool
    let glowRadius: Double
    
    @State private var breathing = false
    
    var body: some View {
        Group {
            switch shape {
            case "star":
                Image(systemName: "star.fill")
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .foregroundColor(color)
                    .padding(3)
            case "sparkle":
                Image(systemName: "sparkles")
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .foregroundColor(color)
                    .padding(3)
            case "heart":
                Image(systemName: "heart.fill")
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .foregroundColor(color)
                    .padding(3)
            default: // circle
                Circle()
                    .fill(color)
                    .overlay(Circle().stroke(Color.white.opacity(0.6), lineWidth: 1.5))
                    .padding(2)
            }
        }
        .shadow(color: hasGlow ? glowColor : .clear, radius: breathing ? CGFloat(glowRadius * 1.5) : CGFloat(glowRadius * 0.7))
        .scaleEffect(breathing ? 1.15 : 0.85)
        .onAppear {
            withAnimation(.easeInOut(duration: 0.7).repeatForever(autoreverses: true)) {
                breathing = true
            }
        }
    }
}
