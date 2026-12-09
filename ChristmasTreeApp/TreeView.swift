import SwiftUI

// MARK: - 松枝层形状：顶部尖、两侧微鼓、底部一排扇形波浪边
// 不再用简单三角形；底部波浪边 + 下面的绒球让枝叶看起来蓬松、有松针簇感。
private struct ScallopedBranchShape: Shape {
    var scallops: Int = 7

    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var path = Path()
        // 树尖
        path.move(to: CGPoint(x: w * 0.5, y: 0))
        // 右侧枝：微微外鼓的曲线，不是直线
        path.addQuadCurve(
            to: CGPoint(x: w, y: h * 0.86),
            control: CGPoint(x: w * 0.80, y: h * 0.42)
        )
        // 底部：从右到左一排下垂的扇形波浪，每一瓣就是一簇松枝
        let step = w / CGFloat(max(1, scallops))
        for i in 0..<scallops {
            let x0 = w - step * CGFloat(i)
            let x1 = w - step * CGFloat(i + 1)
            path.addQuadCurve(
                to: CGPoint(x: x1, y: h * 0.94),
                control: CGPoint(x: (x0 + x1) * 0.5, y: h * 1.08)
            )
        }
        // 左侧枝回树尖
        path.addQuadCurve(
            to: CGPoint(x: w * 0.5, y: 0),
            control: CGPoint(x: w * 0.20, y: h * 0.42)
        )
        path.closeSubpath()
        return path
    }
}

// MARK: - 确定性伪随机（每层、每个序号固定，不闪烁）
private func seeded(_ tier: Int, _ i: Int, _ salt: Double = 0) -> Double {
    let v = sin(Double(tier * 37 + i * 17) * 12.9898 + salt) * 43758.5453
    return v - floor(v)
}

// MARK: - 一层松枝：渐变 + 积雪 + 松针纹理 + 底部绒球
private struct BranchTierView: View {
    var tier: Int
    var width: CGFloat
    var height: CGFloat

    var body: some View {
        ZStack {
            // 底层阴影：比主枝稍大、往下错一点，层与层之间有立体感
            ScallopedBranchShape(scallops: 7)
                .fill(Theme.pineDeep)
                .frame(width: width, height: height)
                .offset(y: height * 0.05)
                .opacity(0.85)

            // 主枝：深浅绿渐变，上亮下暗
            ScallopedBranchShape(scallops: 7)
                .fill(
                    LinearGradient(
                        colors: [
                            tier % 2 == 0 ? Theme.pineLight : Theme.pineMid,
                            Theme.pine,
                            Theme.pineDark
                        ],
                        startPoint: .top, endPoint: .bottom
                    )
                )
                .frame(width: width, height: height)
                .shadow(color: .black.opacity(0.25), radius: 6, y: 3)

            // 枝面高光：顶部一条柔光，让每层都有受光面
            ScallopedBranchShape(scallops: 7)
                .fill(
                    LinearGradient(
                        colors: [Color.white.opacity(0.16), Color.clear],
                        startPoint: .top, endPoint: .center
                    )
                )
                .frame(width: width, height: height * 0.62)
                .offset(y: -height * 0.19)

            // 积雪：顶部一层厚雪 + 枝尖上的雪点（对照 UI 图：枝头都带白霜）
            Ellipse()
                .fill(Color.white.opacity(0.92))
                .frame(width: width * 0.46, height: max(7, height * 0.07))
                .offset(y: -height * 0.34)
            Ellipse()
                .fill(Color.white.opacity(0.75))
                .frame(width: width * 0.30, height: max(5, height * 0.045))
                .offset(x: width * 0.18, y: -height * 0.18)
            Ellipse()
                .fill(Color.white.opacity(0.75))
                .frame(width: width * 0.26, height: max(5, height * 0.045))
                .offset(x: -width * 0.20, y: -height * 0.12)
            // 底部每一瓣松枝尖上都有一点雪
            ForEach(0..<5) { j in
                Circle()
                    .fill(Color.white.opacity(0.85))
                    .frame(width: 7 + CGFloat(j % 2) * 3, height: 7 + CGFloat(j % 2) * 3)
                    .offset(
                        x: width * (-0.36 + Double(j) * 0.18),
                        y: height * (0.40 + seeded(tier, j, 3) * 0.05)
                    )
            }

            // 松针纹理：细短斜线，亮绿和暗绿交错
            ForEach(0..<14) { i in
                RoundedRectangle(cornerRadius: 1)
                    .fill(i % 3 == 0 ? Color.white.opacity(0.10) : Theme.pineLight.opacity(0.45))
                    .frame(width: 1.6, height: height * 0.16)
                    .rotationEffect(.degrees(-28 + seeded(tier, i, 7) * 56))
                    .offset(
                        x: width * (-0.38 + seeded(tier, i, 11) * 0.76),
                        y: height * (-0.22 + seeded(tier, i, 13) * 0.55)
                    )
            }

            // 底部绒球：沿波浪边叠一排深浅不一的松针团，打破直线边缘
            ForEach(0..<7) { j in
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [j % 2 == 0 ? Theme.pineLight : Theme.pineMid, Theme.pineDark],
                            center: .center, startRadius: 2, endRadius: 12
                        )
                    )
                    .frame(width: 16 + CGFloat(j % 3) * 5, height: 16 + CGFloat(j % 3) * 5)
                    .offset(
                        x: width * (-0.40 + Double(j) * 0.133),
                        y: height * 0.44
                    )
            }
        }
        .frame(width: width, height: height)
    }
}

// MARK: - 松果装饰（棕色鳞片叠成的松果）
private struct PineConeView: View {
    var size: CGFloat = 24

    var body: some View {
        ZStack {
            // 果身
            Ellipse()
                .fill(
                    LinearGradient(
                        colors: [Color(red: 0.55, green: 0.36, blue: 0.18), Color(red: 0.32, green: 0.20, blue: 0.10)],
                        startPoint: .top, endPoint: .bottom
                    )
                )
                .frame(width: size * 0.72, height: size)
                .shadow(color: .black.opacity(0.35), radius: 3, y: 2)
            // 鳞片：三排小椭圆
            ForEach(0..<3) { row in
                HStack(spacing: 1) {
                    ForEach(0..<2) { _ in
                        Ellipse()
                            .fill(Color(red: 0.68, green: 0.47, blue: 0.25))
                            .frame(width: size * 0.26, height: size * 0.16)
                    }
                }
                .offset(y: -size * 0.26 + CGFloat(row) * size * 0.26)
            }
            // 顶部小柄
            RoundedRectangle(cornerRadius: 1)
                .fill(Color(red: 0.32, green: 0.20, blue: 0.10))
                .frame(width: 3, height: size * 0.18)
                .offset(y: -size * 0.55)
        }
        .frame(width: size, height: size)
    }
}

// MARK: - 小金铃铛装饰
private struct BellDecorationView: View {
    var size: CGFloat = 26

    var body: some View {
        ZStack {
            // 铃身
            Path { path in
                let w = size
                let h = size
                path.move(to: CGPoint(x: w * 0.5, y: 0))
                path.addQuadCurve(to: CGPoint(x: w * 0.92, y: h * 0.78), control: CGPoint(x: w * 0.82, y: h * 0.30))
                path.addQuadCurve(to: CGPoint(x: w * 0.08, y: h * 0.78), control: CGPoint(x: w * 0.5, y: h * 0.92))
                path.addQuadCurve(to: CGPoint(x: w * 0.5, y: 0), control: CGPoint(x: w * 0.18, y: h * 0.30))
                path.closeSubpath()
            }
            .fill(
                LinearGradient(colors: [Theme.goldLight, Theme.gold, Color(red: 0.55, green: 0.38, blue: 0.12)], startPoint: .topLeading, endPoint: .bottomTrailing)
            )
            .shadow(color: .black.opacity(0.35), radius: 3, y: 2)
            // 高光
            Ellipse()
                .fill(Color.white.opacity(0.6))
                .frame(width: size * 0.18, height: size * 0.28)
                .offset(x: -size * 0.16, y: -size * 0.10)
                .rotationEffect(.degrees(18))
            // 铃舌
            Circle()
                .fill(Theme.goldLight)
                .frame(width: size * 0.20, height: size * 0.20)
                .offset(y: size * 0.46)
            // 顶部小环
            Circle()
                .fill(Theme.gold)
                .frame(width: size * 0.16, height: size * 0.16)
                .offset(y: -size * 0.52)
        }
        .frame(width: size, height: size)
    }
}

// MARK: - 装饰圆球：径向渐变 + 高光 + 顶部小盖，有质感（不是扁平圆点）
private struct DecorativeBaubleView: View {
    var color: Color
    var size: CGFloat

    var body: some View {
        ZStack {
            Circle()
                .fill(
                    RadialGradient(
                        colors: [Color.white.opacity(0.85), color.opacity(0.95), color, color.opacity(0.55)],
                        center: UnitPoint(x: 0.32, y: 0.28), startRadius: 1, endRadius: size * 0.55
                    )
                )
                .frame(width: size, height: size)
                .shadow(color: .black.opacity(0.4), radius: 4, y: 3)
            // 高光点
            Circle()
                .fill(Color.white.opacity(0.75))
                .frame(width: size * 0.24, height: size * 0.24)
                .offset(x: -size * 0.22, y: -size * 0.24)
            // 顶部小金盖
            RoundedRectangle(cornerRadius: 1.5)
                .fill(Theme.gold)
                .frame(width: size * 0.28, height: size * 0.12)
                .offset(y: -size * 0.52)
        }
        .frame(width: size, height: size)
    }
}

// MARK: - 树顶金星（接口不变：size 默认 54）
struct TreeStarView: View {
    var size: CGFloat = 54
    @State private var pulsing = false

    var body: some View {
        ZStack {
            // 三层光晕：更大更亮，星星在夜空里发光
            Circle()
                .fill(Theme.gold.opacity(0.14))
                .frame(width: size * 3.2, height: size * 3.2)
                .blur(radius: 10)
            Circle()
                .fill(Theme.gold.opacity(0.28))
                .frame(width: size * 2.1, height: size * 2.1)
                .blur(radius: 6)
            Image(systemName: "star.fill")
                .resizable()
                .scaledToFit()
                .frame(width: size * 1.7, height: size * 1.7)
                .foregroundStyle(Theme.gold.opacity(0.35))
                .blur(radius: 6)
            // 星星本体
            Image(systemName: "star.fill")
                .resizable()
                .scaledToFit()
                .frame(width: size, height: size)
                .foregroundStyle(
                    LinearGradient(colors: [Color(red: 1.0, green: 0.94, blue: 0.70), Theme.goldLight, Theme.gold], startPoint: .top, endPoint: .bottom)
                )
                .shadow(color: Theme.gold.opacity(0.9), radius: 18)
                .scaleEffect(pulsing ? 1.12 : 1.0)
            // 星芒：四角小亮点
            ForEach(0..<4) { i in
                Image(systemName: "sparkle")
                    .resizable()
                    .scaledToFit()
                    .frame(width: size * 0.22, height: size * 0.22)
                    .foregroundStyle(Color(red: 1.0, green: 0.92, blue: 0.65))
                    .offset(
                        x: cos(Double(i) * .pi / 2 + .pi / 4) * size * 0.85,
                        y: sin(Double(i) * .pi / 2 + .pi / 4) * size * 0.85
                    )
                    .opacity(pulsing ? 1.0 : 0.4)
            }
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 1.6).repeatForever(autoreverses: true)) {
                pulsing = true
            }
        }
    }
}

// MARK: - 单个挂饰（可拖动、点开许愿；接口不变）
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
                // 圆球：径向渐变 + 大高光 + 小金盖，比原来更有质感
                ZStack {
                    Circle()
                        .fill(
                            RadialGradient(colors: [Color.white.opacity(0.7), ornament.color.color.opacity(0.95), ornament.color.color, ornament.color.color.opacity(0.55)], center: UnitPoint(x: 0.35, y: 0.3), startRadius: 2, endRadius: 26)
                        )
                        .shadow(color: .black.opacity(0.35), radius: 5, y: 3)
                    Circle()
                        .fill(Color.white.opacity(0.6))
                        .frame(width: 13, height: 13)
                        .offset(x: -10, y: -11)
                    RoundedRectangle(cornerRadius: 1.5)
                        .fill(Theme.gold)
                        .frame(width: 10, height: 4)
                        .offset(y: -26)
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

// MARK: - 圣诞树本体：8 层波浪松枝 + 积雪 + 灯串 + 装饰球 / 松果 / 铃铛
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
                // 树干：加宽、带木纹
                ZStack {
                    RoundedRectangle(cornerRadius: 6)
                        .fill(
                            LinearGradient(colors: [Color(red: 0.42, green: 0.28, blue: 0.14), Color(red: 0.25, green: 0.15, blue: 0.07)], startPoint: .leading, endPoint: .trailing)
                        )
                        .frame(width: 30, height: treeHeight * 0.09)
                    RoundedRectangle(cornerRadius: 2)
                        .fill(Color.white.opacity(0.12))
                        .frame(width: 4, height: treeHeight * 0.08)
                        .offset(x: -6)
                }
                .position(x: size.width / 2, y: treeHeight * 0.94)

                // 树身背影：比最宽一层再宽一点的深色轮廓，树不会显得单薄
                ScallopedBranchShape(scallops: 7)
                    .fill(Theme.pineDeep.opacity(0.9))
                    .frame(width: treeWidth * 1.02, height: treeHeight * 0.82)
                    .position(x: size.width / 2, y: treeHeight * 0.52)

                // 8 层松枝（下宽上窄，层层重叠，树形占满画面）
                ForEach(0..<8) { tier in
                    let width = treeWidth * (0.34 + CGFloat(tier) * 0.095)
                    let height = treeHeight * 0.24
                    let centerY = treeHeight * 0.155 + CGFloat(tier) * treeHeight * 0.105
                    BranchTierView(tier: tier, width: width, height: height)
                        .position(x: size.width / 2, y: centerY)
                }

                // 灯串：更密更亮（56 盏）
                if store.settings.lightsOn {
                    LightsView(count: 56, effect: store.settings.lightEffect, speed: store.settings.blinkSpeed)
                        .frame(width: treeWidth, height: treeHeight * 0.88)
                        .position(x: size.width / 2, y: treeHeight * 0.47)
                }

                // 松果装饰：固定位置，藏在枝叶间（对照 UI 图）
                ForEach(pineConeSpots, id: \.x) { spot in
                    PineConeView(size: spot.size)
                        .position(x: spot.x * treeWidth, y: spot.y * treeHeight)
                        .rotationEffect(.degrees(spot.tilt))
                }

                // 小金铃铛装饰
                ForEach(bellSpots, id: \.x) { spot in
                    BellDecorationView(size: spot.size)
                        .position(x: spot.x * treeWidth, y: spot.y * treeHeight)
                        .rotationEffect(.degrees(spot.tilt))
                }

                // 装饰圆球：更大、有质感（按自定义数量）
                ForEach(decorativeBaubles(count: store.settings.ornamentCount)) { point in
                    DecorativeBaubleView(color: point.color, size: point.size)
                        .position(x: point.x * treeWidth, y: point.y * treeHeight * 0.86 + treeHeight * 0.06)
                }

                // 树顶金星：更大更亮
                Button { onTapStar?() } label: {
                    TreeStarView(size: min(72, treeWidth * 0.22))
                }
                .buttonStyle(.plain)
                .position(x: size.width / 2, y: treeHeight * 0.05)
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

    // 松果 / 铃铛的固定相对位置（x, y, 大小，倾斜角）
    private struct DecorSpot {
        let x: Double
        let y: Double
        let size: CGFloat
        let tilt: Double
    }

    private var pineConeSpots: [DecorSpot] {
        [
            DecorSpot(x: 0.38, y: 0.32, size: 22, tilt: -8),
            DecorSpot(x: 0.63, y: 0.44, size: 24, tilt: 10),
            DecorSpot(x: 0.40, y: 0.58, size: 23, tilt: 6),
            DecorSpot(x: 0.68, y: 0.68, size: 22, tilt: -12),
            DecorSpot(x: 0.30, y: 0.76, size: 24, tilt: 8),
        ]
    }

    private var bellSpots: [DecorSpot] {
        [
            DecorSpot(x: 0.58, y: 0.36, size: 24, tilt: 8),
            DecorSpot(x: 0.34, y: 0.52, size: 26, tilt: -10),
            DecorSpot(x: 0.66, y: 0.60, size: 24, tilt: 12),
        ]
    }

    /// 装饰球的确定性位置：按 y 越往下越宽，落在树形内
    private struct BaublePoint: Identifiable {
        let id: Int
        let x: Double
        let y: Double
        let size: CGFloat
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
            let size: CGFloat = 16 + CGFloat(next() * 7)
            points.append(BaublePoint(id: i, x: x, y: y, size: size, color: palette[i % palette.count]))
        }
        return points
    }
}

// MARK: - 灯串（接口不变：count / effect / speed）
private struct LightsView: View {
    var count: Int
    var effect: LightEffect
    var speed: Double

    var body: some View {
        TimelineView(.animation(minimumInterval: 0.08, paused: false)) { timeline in
            let t = timeline.date.timeIntervalSinceReferenceDate
            Canvas { context, size in
                // 先算出所有灯的位置
                var points: [(x: CGFloat, y: CGFloat, color: Color, alpha: Double)] = []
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
                    points.append((x: x * size.width, y: y * size.height, color: color, alpha: alpha))
                }
                // 灯线：把灯串起来，像真的绕在树上的电线
                if points.count > 1 {
                    var wire = Path()
                    wire.move(to: CGPoint(x: points[0].x, y: points[0].y))
                    for point in points.dropFirst() {
                        wire.addLine(to: CGPoint(x: point.x, y: point.y))
                    }
                    context.stroke(wire, with: .color(Color(red: 0.85, green: 0.70, blue: 0.35).opacity(0.55)), lineWidth: 1)
                }
                // 灯珠：更亮、光晕更大
                for point in points {
                    let r: CGFloat = 4.2
                    var glow = Path()
                    glow.addEllipse(in: CGRect(x: point.x - r * 3.0, y: point.y - r * 3.0, width: r * 6.0, height: r * 6.0))
                    context.fill(glow, with: .color(point.color.opacity(point.alpha * 0.22)))
                    var mid = Path()
                    mid.addEllipse(in: CGRect(x: point.x - r * 1.6, y: point.y - r * 1.6, width: r * 3.2, height: r * 3.2))
                    context.fill(mid, with: .color(point.color.opacity(point.alpha * 0.45)))
                    var path = Path()
                    path.addEllipse(in: CGRect(x: point.x - r, y: point.y - r, width: r * 2, height: r * 2))
                    context.fill(path, with: .color(point.color.opacity(point.alpha)))
                    var core = Path()
                    core.addEllipse(in: CGRect(x: point.x - r * 0.45, y: point.y - r * 0.45, width: r * 0.9, height: r * 0.9))
                    context.fill(core, with: .color(.white.opacity(point.alpha * 0.9)))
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
