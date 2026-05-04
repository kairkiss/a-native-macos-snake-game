import Cocoa
import SwiftUI

// 设计一个苹果风格的 Snake Logo
struct IconView: View {
    var body: some View {
        ZStack {
            // 背景渐变
            RoundedRectangle(cornerRadius: 220, style: .continuous)
                .fill(LinearGradient(colors: [Color(white: 0.15), Color(white: 0.05)], startPoint: .topLeading, endPoint: .bottomTrailing))
            
            // 蛇身路径
            VStack(spacing: 40) {
                HStack(spacing: 40) {
                    neonBlock(color: .blue)
                    neonBlock(color: .blue)
                    neonBlock(color: .blue)
                }
                HStack(spacing: 40) {
                    Spacer().frame(width: 140)
                    neonBlock(color: .blue)
                }
                HStack(spacing: 40) {
                    neonBlock(color: .cyan)
                    neonBlock(color: .blue)
                    neonBlock(color: .blue)
                }
            }
            .rotationEffect(.degrees(-15))
        }
        .frame(width: 1024, height: 1024)
    }
    
    func neonBlock(color: Color) -> some View {
        RoundedRectangle(cornerRadius: 30)
            .fill(color)
            .shadow(color: color, radius: 20)
            .frame(width: 140, height: 140)
    }
}

// 渲染并保存
let view = IconView()
let hostingView = NSHostingView(rootView: view)
hostingView.frame = NSRect(x: 0, y: 0, width: 1024, height: 1024)

// 关键：将 NSHostingView 渲染为位图
let bitmap = hostingView.bitmapImageRepForCachingDisplay(in: hostingView.bounds)!
hostingView.cacheDisplay(in: hostingView.bounds, to: bitmap)

let image = NSImage(size: hostingView.bounds.size)
image.addRepresentation(bitmap)

if let data = bitmap.representation(using: .png, properties: [:]) {
    let desktopPath = "/Users/blackmac/Desktop/桌面贪吃蛇/AppIcon.png"
    try? data.write(to: URL(fileURLWithPath: desktopPath))
    print("Logo PNG generated at \(desktopPath)")
}
