import SwiftUI

// MARK: - 三角形松枝层
private struct TriangleShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.addQuadCurve(
            to: CGPoint(x: rect.minX, y: rect.maxY),
            control: CGPoint(x: rect.midX, y: rect.maxY + rect.height * 0.18)
        )
        path.closeSubpath()
        return path
    }
}

// MARK: - 树顶金星
struct TreeStarView: View {
    var size: CGFloat = 54
    @State private var pulsing = false

    var body: some View {
        ZStack {
            Image(systemName: "star.fill")
                .resizable()
                .scaledToFit()
                .frame(width: size * 1.7, height: size * 1.7)
                .foregroundStyle(Theme.gold.opacity(0.25))
                .blur(radius: 8)
            Image(systemName: "star.fill")
                .resizable()
                .scaledToFit()
                .frame(width: size, height: size)
                .foregroundStyle(
                    LinearGradient(colors: [Theme.goldLight, Theme.gold], startPoint: .top, endPoint: .bottom)
                )
                .shadow(color: Theme.gold.opacity(0.8), radius: 14)
                .scaleEffect(pulsing ? 1.12 : 1.0)
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 1.6).repeatForever(autoreverses: true)) {
                pulsing = true
            }
        }
    }
}

// MARK: - 单个挂饰（可拖动、点开许愿）
struct OrnamentView: View {
    @EnvironmentObject var store: TreeStore
    var ornament: Ornament
    var treeWidth: CGFloat
    var treeHeight: CGFloat
    var interactive: Bool = true
    var onTap: ((Ornament) -> Void)? = nil

    @State private var dragOffset: CGSize = .zero
    @State private var swaying = false

    var body: some View {
        VStack(spacing: 0) {
            // 挂绳
            Rectangle()
                .fill(Theme.gold.opacity(0.85))
                .frame(width: 1.5, height: 16)
            // 挂饰本体
            ornamentBody
                .frame(width: 52, height: 52)
            // 名字牌
            nameTag
                .padding(.top, 4)
        }
        .rotationEffect(.degrees(swaying ? 2.5 : -2.5), anchor: .top)
        .offset(dragOffset)
        .onAppear {
            guard interactive else { return }
            withAnimation(.easeInOut(duration: 2.2 + Double(abs(ornament.id.hashValue % 10)) * 0.1).repeatForever(autoreverses: true)) {
                swaying = true
            }
        }
        .onTapGesture {
            guard interactive else { return }
            onTap?(ornament)
        }
        .gesture(
            DragGesture()
                .onChanged { value in
                    guard interactive else { return }
                    dragOffset = value.translation
                }
                .onEnded { value in
                    guard interactive else { return }
                    var updated = ornament
                    updated.x = min(0.92, max(0.08, ornament.x + value.translation.width / max(1, treeWidth)))
                    updated.y = min(0.92, max(0.10, ornament.y + value.translation.height / max(1, treeHeight)))
                    store.update(updated)
                    dragOffset = .zero
                }
        )
    }

    @ViewBuilder
    private var ornamentBody: some View {
        if let data = ornament.photoData, let image = UIImage(data: data) {
            // 照片挂饰：照片放进金色圆球
            ZStack {
                Circle()
                    .fill(
                        RadialGradient(colors: [Theme.goldLight, Theme.gold, Color(red: 0.55, green: 0.38, blue: 0.12)], center: .center, startRadius: 4, endRadius: 26)
                    )
                    .shadow(color: .black.opacity(0.35), radius: 5, y: 3)
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 38, height: 38)
                    .clipShape(Circle())
                    .overlay(Circle().stroke(Theme.goldLight, lineWidth: 1.5))
            }
        } else {
            switch ornament.shape {
            case .star:
                Image(systemName: "star.fill")
                    .resizable().scaledToFit()
                    .foregroundStyle(ornament.color.color)
                    .shadow(color: ornament.color.color.opacity(0.7), radius: 8)
            case .bauble:
                ZStack {
                    Circle()
                        .fill(
                            RadialGradient(colors: [ornament.color.color.opacity(0.95), ornament.color.color, ornament.color.color.opacity(0.55)], center: UnitPoint(x: 0.35, y: 0.3), startRadius: 2, endRadius: 26)
                        )
                        .shadow(color: .black.opacity(0.35), radius: 5, y: 3)
                    Circle()
                        .fill(Color.white.opacity(0.55))
                        .frame(width: 12, height: 12)
                        .offset(x: -10, y: -11)
                }
            case .bell:
                Image(systemName: "bell.fill")
                    .resizable().scaledToFit()
                    .foregroundStyle(ornament.color.color)
                    .shadow(color: ornament.color.color.opacity(0.7), radius: 8)
            case .snowflake:
                Image(systemName: "snowflake")
                    .resizable().scaledToFit()
                    .foregroundStyle(ornament.color.color)
                    .shadow(color: .white.opacity(0.6), radius: 8)
            }
        }
    }

    @ViewBuilder
    private var nameTag: some View {
        let text = Text(ornament.name.isEmpty ? "未命名" : ornament.name)
            .font(ornament.tagStyle == .handwritten
                  ? .system(size: 13, weight: .semibold, design: .serif).italic()
                  : .system(size: 13, weight: .semibold))
            .lineLimit(1)
        switch ornament.tagStyle {
        case .wooden:
            text
                .foregroundStyle(Theme.woodDark)
                .padding(.horizontal, 10).padding(.vertical, 5)
                .background(
                    Capsule().fill(Theme.wood)
                        .overlay(Capsule().stroke(Color.white.opacity(0.35), lineWidth: 1))
                )
                .shadow(color: .black.opacity(0.3), radius: 3, y: 2)
        case .rounded:
            text
                .foregroundStyle(Color(red: 0.2, green: 0.14, blue: 0.08))
                .padding(.horizontal, 10).padding(.vertical, 5)
                .background(Capsule().fill(Color.white.opacity(0.92)))
                .shadow(color: .black.opacity(0.3), radius: 3, y: 2)
        case .handwritten:
            text
                .foregroundStyle(Theme.woodDark)
                .padding(.horizontal, 10).padding(.vertical, 5)
                .background(
                    RoundedRectangle(cornerRadius: 6).fill(Theme.champagne)
                        .overlay(RoundedRectangle(cornerRadius: 6).stroke(Theme.gold.opacity(0.6), lineWidth: 1))
                )
                .shadow(color: .black.opacity(0.3), radius: 3, y: 2)
        }
    }
}

// MARK: - 圣诞树本体：手绘分层松枝 + 积雪 + 灯串 + 装饰球
struct TreeView: View {
    @EnvironmentObject var store: TreeStore
    var interactive: Bool = true
    var onSelectOrnament: ((Ornament) -> Void)? = nil
    var onTapStar: (() -> Void)? = nil

    var body: some View {
        GeometryReader { geometry in
            let size = geometry.size
            let treeWidth = size.width
            let treeHeight = size.height
            ZStack(alignment: .top) {
                // 树干
                RoundedRectangle(cornerRadius: 6)
                    .fill(Color(red: 0.32, green: 0.20, blue: 0.10))
                    .frame(width: 26, height: treeHeight * 0.09)
                    .position(x: size.width / 2, y: treeHeight * 0.94)

                // 5 层松枝（下宽上窄，层层叠叠）
                ForEach(0..<5) { tier in
                    let width = treeWidth * (0.96 - CGFloat(tier) * 0.165)
                    let height = treeHeight * 0.30
                    let centerY = treeHeight * 0.88 - CGFloat(tier) * treeHeight * 0.165
                    ZStack {
                        TriangleShape()
                            .fill(
                                LinearGradient(
                                    colors: [tier % 2 == 0 ? Theme.pineLight : Theme.pine, Theme.pineDark],
                                    startPoint: .top, endPoint: .bottom
                                )
                            )
                        // 积雪：每层顶部一条白边
                        Ellipse()
                            .fill(Color.white.opacity(0.85))
                            .frame(width: width * 0.52, height: 10)
                            .offset(y: -height * 0.32)
                        // 枝叶纹理：几条淡淡的横线
                        ForEach(0..<3) { line in
                            RoundedRectangle(cornerRadius: 2)
                                .fill(Color.white.opacity(0.07))
                                .frame(width: width * (0.55 - CGFloat(line) * 0.1), height: 3)
                                .offset(y: -height * 0.10 + CGFloat(line) * height * 0.22)
                        }
                    }
                    .frame(width: width, height: height)
                    .position(x: size.width / 2, y: centerY)
                }

                // 灯串：沿树形收窄分布，呼吸闪烁
                if store.settings.lightsOn {
                    LightsView(count: 34, effect: store.settings.lightEffect, speed: store.settings.blinkSpeed)
                        .frame(width: treeWidth, height: treeHeight * 0.86)
                        .position(x: size.width / 2, y: treeHeight * 0.48)
                }

                // 装饰小球（按自定义数量）
                ForEach(decorativeBaubles(count: store.settings.ornamentCount)) { point in
                    Circle()
                        .fill(point.color)
                        .frame(width: 13, height: 13)
                        .shadow(color: point.color.opacity(0.7), radius: 4)
                        .position(x: point.x * treeWidth, y: point.y * treeHeight * 0.86 + treeHeight * 0.06)
                }

                // 树顶金星
                Button { onTapStar?() } label: {
                    TreeStarView(size: min(54, treeWidth * 0.16))
                }
                .buttonStyle(.plain)
                .position(x: size.width / 2, y: treeHeight * 0.055)
                .disabled(!interactive)

                // 名字挂饰（可拖动）
                ForEach(store.ornaments) { ornament in
                    OrnamentView(
                        ornament: ornament,
                        treeWidth: treeWidth,
                        treeHeight: treeHeight,
                        interactive: interactive,
                        onTap: onSelectOrnament
                    )
                    .position(x: ornament.x * treeWidth, y: ornament.y * treeHeight)
                }

                // 树下小礼物
                HStack(spacing: 10) {
                    giftBox(color: .red, size: 30)
                    giftBox(color: Theme.gold, size: 36)
                    giftBox(color: .red, size: 26)
                }
                .position(x: size.width / 2, y: treeHeight * 0.985)
            }
        }
    }

    private func giftBox(color: Color, size: CGFloat) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: 5)
                .fill(color)
                .frame(width: size, height: size)
                .shadow(color: .black.opacity(0.35), radius: 4, y: 2)
            Rectangle().fill(Theme.goldLight).frame(width: 4, height: size)
            Rectangle().fill(Theme.goldLight).frame(width: size, height: 4)
        }
    }

    /// 装饰球的确定性位置：按 y 越往下越宽，落在树形内
    private struct BaublePoint: Identifiable {
        let id: Int
        let x: Double
        let y: Double
        let color: Color
    }

    private func decorativeBaubles(count: Int) -> [BaublePoint] {
        let palette: [Color] = [Color(red: 0.85, green: 0.65, blue: 0.25), Color(red: 0.72, green: 0.16, blue: 0.18), Color(red: 0.93, green: 0.83, blue: 0.62)]
        var points: [BaublePoint] = []
        var seed: UInt64 = 7
        func next() -> Double {
            seed = seed &* 6364136223846793005 &+ 1442695040888963407
            return Double(seed >> 11) / Double(1 << 53)
        }
        for i in 0..<count {
            let y = 0.18 + next() * 0.68
            let halfWidth = 0.08 + y * 0.42
            let x = 0.5 + (next() - 0.5) * 2 * halfWidth
            points.append(BaublePoint(id: i, x: x, y: y, color: palette[i % palette.count]))
        }
        return points
    }
}

// MARK: - 灯串
private struct LightsView: View {
    var count: Int
    var effect: LightEffect
    var speed: Double

    var body: some View {
        TimelineView(.animation(minimumInterval: 0.08, paused: false)) { timeline in
            let t = timeline.date.timeIntervalSinceReferenceDate
            Canvas { context, size in
                for i in 0..<count {
                    let f = Double(i) / Double(max(1, count))
                    let y = 0.08 + f * 0.84
                    let halfWidth = 0.06 + y * 0.40
                    // 灯串呈波浪形缠绕
                    let x = 0.5 + sin(f * 22.0) * halfWidth * 0.85
                    let color = lightColor(index: i)
                    var alpha = 1.0
                    switch effect {
                    case .warm, .colorful:
                        alpha = 0.75 + 0.25 * sin(t * 1.2 * speed + Double(i) * 0.7)
                    case .twinkle:
                        alpha = 0.25 + 0.75 * pow(max(0, sin(t * 2.0 * speed + Double(i) * 1.3)), 2)
                    }
                    let r: CGFloat = 3.5
                    var path = Path()
                    path.addEllipse(in: CGRect(x: x * size.width - r, y: y * size.height - r, width: r * 2, height: r * 2))
                    context.fill(path, with: .color(color.opacity(alpha)))
                    // 光晕
                    var glow = Path()
                    glow.addEllipse(in: CGRect(x: x * size.width - r * 2.2, y: y * size.height - r * 2.2, width: r * 4.4, height: r * 4.4))
                    context.fill(glow, with: .color(color.opacity(alpha * 0.18)))
                }
            }
        }
        .allowsHitTesting(false)
    }

    private func lightColor(index: Int) -> Color {
        switch effect {
        case .warm, .twinkle:
            return Color(red: 1.0, green: 0.82, blue: 0.45)
        case .colorful:
            let palette: [Color] = [.red, .yellow, .green, .blue, Color(red: 1.0, green: 0.82, blue: 0.45)]
            return palette[index % palette.count]
        }
    }
}
