import SwiftUI

// MARK: - 优雅深蓝圣诞夜配色（第三版已确认方向：深蓝 + 暖金，拒绝粉色卡通）
enum Theme {
    static let nightTop = Color(red: 0.04, green: 0.06, blue: 0.16)
    static let nightBottom = Color(red: 0.10, green: 0.16, blue: 0.32)
    static let gold = Color(red: 0.85, green: 0.65, blue: 0.25)
    static let goldLight = Color(red: 0.96, green: 0.83, blue: 0.55)
    static let champagne = Color(red: 0.93, green: 0.83, blue: 0.62)
    static let wood = Color(red: 0.82, green: 0.68, blue: 0.48)
    static let woodDark = Color(red: 0.42, green: 0.28, blue: 0.14)
    static let pineDark = Color(red: 0.07, green: 0.22, blue: 0.14)
    static let pineDeep = Color(red: 0.05, green: 0.18, blue: 0.11)
    static let pine = Color(red: 0.12, green: 0.34, blue: 0.22)
    static let pineMid = Color(red: 0.16, green: 0.40, blue: 0.26)
    static let pineLight = Color(red: 0.20, green: 0.46, blue: 0.30)
    static let cardBackground = Color.white.opacity(0.08)
    static let cardBorder = Color.white.opacity(0.14)

    static var nightGradient: LinearGradient {
        LinearGradient(
            colors: [nightTop, nightBottom],
            startPoint: .top, endPoint: .bottom
        )
    }
}

extension View {
    /// 磨砂玻璃卡片（主界面底部按钮 / 自定义面板用）
    func frostedCard(cornerRadius: CGFloat = 20) -> some View {
        background(
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .fill(Theme.cardBackground)
                .overlay(
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .stroke(Theme.cardBorder, lineWidth: 1)
                )
        )
    }

    /// 金色主按钮
    func goldButtonStyle() -> some View {
        font(.headline)
            .foregroundStyle(Color(red: 0.25, green: 0.16, blue: 0.05))
            .padding(.vertical, 14)
            .frame(maxWidth: .infinity)
            .background(
                LinearGradient(colors: [Theme.goldLight, Theme.gold], startPoint: .topLeading, endPoint: .bottomTrailing)
            )
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}

// MARK: - 雪花：一片雪的确定性参数（用 TimelineView 按时间算位置，无需 Timer）
struct Snowflake: Identifiable {
    let id = UUID()
    let x: Double        // 0...1 横向位置
    let speed: Double    // 下落速度
    let size: Double     // 2...7
    let drift: Double    // 横向摆动幅度
    let phase: Double

    static func make(count: Int) -> [Snowflake] {
        // 用固定种子式伪随机，保证每次打开画面稳定、不闪烁
        var flakes: [Snowflake] = []
        var seed: UInt64 = 42
        func next() -> Double {
            seed = seed &* 6364136223846793005 &+ 1442695040888963407
            return Double(seed >> 11) / Double(1 << 53)
        }
        for _ in 0..<count {
            flakes.append(Snowflake(
                x: next(),
                speed: 0.02 + next() * 0.05,
                size: 2 + next() * 5,
                drift: 8 + next() * 18,
                phase: next() * 6.28
            ))
        }
        return flakes
    }
}

struct SnowView: View {
    var count: Int = 70
    /// 摇一摇后传入递增的 burst，让雪瞬间变密
    var burst: Int = 0

    private var flakes: [Snowflake] { Snowflake.make(count: count + burst * 20) }

    var body: some View {
        TimelineView(.animation(minimumInterval: 0.05, paused: false)) { timeline in
            let t = timeline.date.timeIntervalSinceReferenceDate
            Canvas { context, size in
                for flake in flakes {
                    let progress = (flake.phase + t * flake.speed).truncatingRemainder(dividingBy: 1.0)
                    let x = flake.x * size.width + sin(t + flake.phase) * flake.drift
                    let y = progress * (size.height + 20) - 10
                    var path = Path()
                    path.addEllipse(in: CGRect(x: x, y: y, width: flake.size, height: flake.size))
                    context.fill(path, with: .color(.white.opacity(0.75)))
                }
            }
        }
        .allowsHitTesting(false)
    }
}

/// 背景光斑（暖金 bokeh，营造圣诞夜氛围）
struct BokehView: View {
    var body: some View {
        TimelineView(.animation(minimumInterval: 0.1, paused: false)) { timeline in
            let t = timeline.date.timeIntervalSinceReferenceDate
            Canvas { context, size in
                for i in 0..<14 {
                    let seed = Double(i) * 1.7
                    let x = (sin(seed) * 0.5 + 0.5) * size.width
                    let y = (cos(seed * 1.3) * 0.5 + 0.5) * size.height
                    let r = 4 + (Double(i % 4)) * 4
                    let alpha = 0.10 + 0.08 * sin(t * 0.6 + seed)
                    var path = Path()
                    path.addEllipse(in: CGRect(x: x - r, y: y - r, width: r * 2, height: r * 2))
                    context.fill(path, with: .color(Theme.gold.opacity(max(0.03, alpha))))
                }
            }
        }
        .allowsHitTesting(false)
    }
}
