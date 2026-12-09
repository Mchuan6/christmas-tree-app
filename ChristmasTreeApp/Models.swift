import SwiftUI

// MARK: - 挂饰形状
enum OrnamentShape: String, CaseIterable, Codable, Identifiable {
    case star, bauble, bell, snowflake

    var id: String { rawValue }

    var title: String {
        switch self {
        case .star: return "星星"
        case .bauble: return "圆球"
        case .bell: return "铃铛"
        case .snowflake: return "雪花"
        }
    }

    var systemImage: String {
        switch self {
        case .star: return "star.fill"
        case .bauble: return "circle.fill"
        case .bell: return "bell.fill"
        case .snowflake: return "snowflake"
        }
    }
}

// MARK: - 挂饰颜色（优雅配色，拒绝粉色卡通）
enum OrnamentColor: String, CaseIterable, Codable, Identifiable {
    case red, gold, champagne, forest, white

    var id: String { rawValue }

    var title: String {
        switch self {
        case .red: return "绯红"
        case .gold: return "暖金"
        case .champagne: return "香槟"
        case .forest: return "墨绿"
        case .white: return "雪白"
        }
    }

    var color: Color {
        switch self {
        case .red: return Color(red: 0.72, green: 0.16, blue: 0.18)
        case .gold: return Color(red: 0.85, green: 0.65, blue: 0.25)
        case .champagne: return Color(red: 0.93, green: 0.83, blue: 0.62)
        case .forest: return Color(red: 0.14, green: 0.35, blue: 0.25)
        case .white: return Color(red: 0.95, green: 0.95, blue: 0.93)
        }
    }

    /// 浅色挂饰用深色字，深色挂饰用浅色字
    var textColor: Color {
        switch self {
        case .champagne, .white, .gold: return Color(red: 0.25, green: 0.16, blue: 0.08)
        case .red, .forest: return .white
        }
    }
}

// MARK: - 名字牌样式
enum NameTagStyle: String, CaseIterable, Codable, Identifiable {
    case wooden, rounded, handwritten

    var id: String { rawValue }

    var title: String {
        switch self {
        case .wooden: return "木牌"
        case .rounded: return "圆角"
        case .handwritten: return "手写"
        }
    }
}

// MARK: - 灯光效果
enum LightEffect: String, CaseIterable, Codable, Identifiable {
    case warm, colorful, twinkle

    var id: String { rawValue }

    var title: String {
        switch self {
        case .warm: return "暖白"
        case .colorful: return "彩色"
        case .twinkle: return "闪烁"
        }
    }
}

// MARK: - 一个挂饰
struct Ornament: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var name: String
    var wish: String = ""
    var shape: OrnamentShape = .bauble
    var color: OrnamentColor = .gold
    var tagStyle: NameTagStyle = .wooden
    /// 在树区域内的相对位置：x 0...1，y 0...1
    var x: Double = 0.5
    var y: Double = 0.5
    /// 照片挂饰：照片以 JPEG 数据存在本地（UserDefaults 里以 JSON 保存，照片会压缩到边长 480）
    var photoData: Data? = nil

    var hasPhoto: Bool { photoData != nil }

    static func sample(_ name: String, x: Double, y: Double, color: OrnamentColor) -> Ornament {
        Ornament(name: name, shape: .bauble, color: color, x: x, y: y)
    }
}

// MARK: - 整棵树的设置
struct TreeSettings: Codable, Equatable {
    var treeName: String = "我的圣诞树"
    var lightEffect: LightEffect = .warm
    var lightsOn: Bool = true
    var snowfall: Bool = true
    /// 树上装饰小球的数量（不含名字挂饰）
    var ornamentCount: Int = 12
    /// 闪烁速度 0.2（慢）... 2.0（快）
    var blinkSpeed: Double = 1.0
    /// 默认新建挂饰的形状 / 颜色 / 名字牌
    var defaultShape: OrnamentShape = .bauble
    var defaultColor: OrnamentColor = .gold
    var defaultTagStyle: NameTagStyle = .wooden
    /// 我的心愿（点树顶星星许愿）
    var myWish: String = ""
    /// 点亮仪式：已点亮的灯数（0...25）
    var litLights: Int = 0
    /// 上次点亮的日期（yyyy-MM-dd），每天只能点亮一次
    var lastLitDate: String = ""
}

// MARK: - 数据中心：全部存在本地 UserDefaults，无后端、无账号
final class TreeStore: ObservableObject {
    @Published var ornaments: [Ornament] = [] {
        didSet { save() }
    }
    @Published var settings: TreeSettings = TreeSettings() {
        didSet { save() }
    }

    private let ornamentsKey = "christmastree.ornaments.v1"
    private let settingsKey = "christmastree.settings.v1"

    init() {
        let hadSavedOrnaments = UserDefaults.standard.data(forKey: ornamentsKey) != nil
        load()
        if !hadSavedOrnaments && ornaments.isEmpty {
            // 首次打开：放几个示例名字，和 UI 图一致，用户可长按名字牌删除 / 点开编辑
            ornaments = [
                .sample("小明", x: 0.18, y: 0.38, color: .champagne),
                .sample("阿琳", x: 0.84, y: 0.40, color: .champagne),
                .sample("爸爸", x: 0.24, y: 0.62, color: .champagne),
                .sample("妈妈", x: 0.78, y: 0.70, color: .champagne),
                .sample("小花", x: 0.50, y: 0.82, color: .champagne),
            ]
        }
    }

    // MARK: 保存 / 读取
    private func save() {
        let encoder = JSONEncoder()
        if let data = try? encoder.encode(ornaments) {
            UserDefaults.standard.set(data, forKey: ornamentsKey)
        }
        if let data = try? encoder.encode(settings) {
            UserDefaults.standard.set(data, forKey: settingsKey)
        }
    }

    private func load() {
        let decoder = JSONDecoder()
        if let data = UserDefaults.standard.data(forKey: ornamentsKey),
           let decoded = try? decoder.decode([Ornament].self, from: data) {
            ornaments = decoded
        }
        if let data = UserDefaults.standard.data(forKey: settingsKey),
           let decoded = try? decoder.decode(TreeSettings.self, from: data) {
            settings = decoded
        }
    }

    // MARK: 操作
    func add(_ ornament: Ornament) {
        ornaments.append(ornament)
    }

    func update(_ ornament: Ornament) {
        guard let index = ornaments.firstIndex(where: { $0.id == ornament.id }) else { return }
        ornaments[index] = ornament
    }

    func remove(_ ornament: Ornament) {
        ornaments.removeAll { $0.id == ornament.id }
    }

    func randomPosition() -> (x: Double, y: Double) {
        (x: Double.random(in: 0.25...0.75), y: Double.random(in: 0.35...0.75))
    }

    /// 距 2026-12-25 的天数；圣诞后显示 0
    var daysToChristmas: Int {
        var calendar = Calendar.current
        calendar.timeZone = TimeZone.current
        let target = calendar.date(from: DateComponents(year: 2026, month: 12, day: 25)) ?? Date()
        let start = calendar.startOfDay(for: Date())
        let end = calendar.startOfDay(for: target)
        let days = calendar.dateComponents([.day], from: start, to: end).day ?? 0
        return max(0, days)
    }

    var todayString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: Date())
    }

    var canLightToday: Bool { settings.lastLitDate != todayString && settings.litLights < 25 }

    /// 点亮一盏灯：每天一次，最多 25 盏；点亮当天解锁一个金色星星挂饰
    @discardableResult
    func lightOne() -> Bool {
        guard canLightToday else { return false }
        settings.litLights += 1
        settings.lastLitDate = todayString
        return true
    }
}
