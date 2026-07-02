//
//  GlassUI.swift
//  esimtools
//
//  玻璃拟态 + 科技感视觉组件
//

import SwiftUI

// MARK: - 背景:伦敦夜景照片 + 暗色遮罩 + 霓虹光斑

struct TechBackground: View {
    @State private var drift = false

    var body: some View {
        GeometryReader { geo in
            ZStack {
                photo(size: geo.size)

                // 压暗照片保证前景可读
                LinearGradient(
                    colors: [.black.opacity(0.50), .black.opacity(0.22), .black.opacity(0.58)],
                    startPoint: .top,
                    endPoint: .bottom
                )

                glow(.purple, size: 560)
                    .offset(x: geo.size.width * 0.32, y: drift ? geo.size.height * 0.38 : geo.size.height * 0.30)
                glow(.blue, size: 420)
                    .offset(x: -geo.size.width * 0.30, y: drift ? -geo.size.height * 0.30 : -geo.size.height * 0.24)

                GridLines()
                    .stroke(.white.opacity(0.035), lineWidth: 0.5)
            }
            .frame(width: geo.size.width, height: geo.size.height)
        }
        .ignoresSafeArea()
        .onAppear {
            withAnimation(.easeInOut(duration: 9).repeatForever(autoreverses: true)) {
                drift = true
            }
        }
    }

    @ViewBuilder
    private func photo(size: CGSize) -> some View {
        #if os(macOS)
        if let image = NSImage(named: "Background") {
            Image(nsImage: image)
                .resizable()
                .scaledToFill()
                .frame(width: size.width, height: size.height)
                .clipped()
        } else {
            fallbackGradient
        }
        #else
        fallbackGradient
        #endif
    }

    private var fallbackGradient: some View {
        LinearGradient(
            colors: [
                Color(red: 0.02, green: 0.04, blue: 0.10),
                Color(red: 0.05, green: 0.07, blue: 0.16),
                Color(red: 0.03, green: 0.05, blue: 0.12),
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    private func glow(_ color: Color, size: CGFloat) -> some View {
        Circle()
            .fill(color.opacity(0.22))
            .frame(width: size, height: size)
            .blur(radius: 110)
    }
}

struct GridLines: Shape {
    var spacing: CGFloat = 48

    func path(in rect: CGRect) -> Path {
        var path = Path()
        var x = rect.minX
        while x <= rect.maxX {
            path.move(to: CGPoint(x: x, y: rect.minY))
            path.addLine(to: CGPoint(x: x, y: rect.maxY))
            x += spacing
        }
        var y = rect.minY
        while y <= rect.maxY {
            path.move(to: CGPoint(x: rect.minX, y: y))
            path.addLine(to: CGPoint(x: rect.maxX, y: y))
            y += spacing
        }
        return path
    }
}

// MARK: - 玻璃卡片

struct GlassCard: ViewModifier {
    var cornerRadius: CGFloat = 24

    func body(content: Content) -> some View {
        content
            .background(
                .ultraThinMaterial,
                in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .strokeBorder(
                        LinearGradient(
                            colors: [.white.opacity(0.35), .white.opacity(0.04)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
            )
            .shadow(color: .black.opacity(0.35), radius: 20, y: 12)
    }
}

extension View {
    func glassCard(cornerRadius: CGFloat = 24) -> some View {
        modifier(GlassCard(cornerRadius: cornerRadius))
    }
}

// MARK: - 霓虹按钮

struct NeonButtonStyle: ButtonStyle {
    var tint: Color = .cyan

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .foregroundStyle(.white)
            .padding(.horizontal, 28)
            .padding(.vertical, 12)
            .background(
                Capsule().fill(
                    LinearGradient(
                        colors: [tint.opacity(0.85), .purple.opacity(0.80)],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
            )
            .overlay(Capsule().strokeBorder(.white.opacity(0.35), lineWidth: 1))
            .shadow(color: tint.opacity(configuration.isPressed ? 0.2 : 0.55), radius: 14, y: 4)
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }
}

// MARK: - 状态徽章

struct StatusBadge: View {
    let text: String
    var color: Color = .green

    var body: some View {
        Text(text)
            .font(.caption.weight(.semibold))
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(color.opacity(0.18), in: Capsule())
            .overlay(Capsule().strokeBorder(color.opacity(0.5), lineWidth: 1))
            .foregroundStyle(color)
    }
}
