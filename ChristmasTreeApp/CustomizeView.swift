import SwiftUI

// MARK: - 自定义面板（对应 UI 图 2：左侧预览 + 右侧设计面板）
struct CustomizeView: View {
    @EnvironmentObject var store: TreeStore
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ZStack {
                Theme.nightGradient.ignoresSafeArea()
                ScrollView {
                    VStack(spacing: 20) {
                        // 实时预览
                        VStack(alignment: .leading, spacing: 8) {
                            Label("预览", systemImage: "tree.fill")
                                .font(.headline).foregroundStyle(Theme.goldLight)
                            TreeView(interactive: false)
                                .frame(height: 300)
                                .frostedCard()
                            Text("已挂饰 \(store.ornaments.count) 个 · 亮灯 · \(store.settings.lightEffect.title)模式")
                                .font(.footnote).foregroundStyle(.white.opacity(0.7))
                        }

                        // 挂饰形状
                        designSection(title: "挂饰形状") {
                            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                                ForEach(OrnamentShape.allCases) { shape in
                                    shapeButton(shape)
                                }
                            }
                        }

                        // 灯光效果
                        designSection(title: "灯光效果") {
                            HStack(spacing: 10) {
                                ForEach(LightEffect.allCases) { effect in
                                    Button { store.settings.lightEffect = effect } label: {
                                        Text(effect.title)
                                            .font(.subheadline).bold()
                                            .foregroundStyle(store.settings.lightEffect == effect ? Color(red: 0.25, green: 0.16, blue: 0.05) : .white)
                                            .padding(.horizontal, 14).padding(.vertical, 10)
                                            .background(
                                                store.settings.lightEffect == effect
                                                    ? Theme.gold
                                                    : Color.white.opacity(0.08)
                                            )
                                            .clipShape(Capsule())
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }

                        // 名字牌样式
                        designSection(title: "名字牌样式") {
                            HStack(spacing: 10) {
                                ForEach(NameTagStyle.allCases) { style in
                                    Button { store.settings.defaultTagStyle = style } label: {
                                        Text(style.title)
                                            .font(.subheadline).bold()
                                            .foregroundStyle(store.settings.defaultTagStyle == style ? Color(red: 0.25, green: 0.16, blue: 0.05) : .white)
                                            .padding(.horizontal, 14).padding(.vertical, 10)
                                            .background(
                                                store.settings.defaultTagStyle == style
                                                    ? Theme.gold
                                                    : Color.white.opacity(0.08)
                                            )
                                            .clipShape(Capsule())
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                            Text("新建挂饰默认用这个名字牌；已挂上的点开名字牌单独改。")
                                .font(.caption).foregroundStyle(.white.opacity(0.55))
                        }

                        // 颜色选择器
                        designSection(title: "颜色选择器") {
                            HStack(spacing: 16) {
                                ForEach(OrnamentColor.allCases) { color in
                                    Button { store.settings.defaultColor = color } label: {
                                        ZStack {
                                            Circle().fill(color.color).frame(width: 44, height: 44)
                                            if store.settings.defaultColor == color {
                                                Image(systemName: "checkmark").bold().foregroundStyle(color.textColor)
                                            }
                                        }
                                        .overlay(Circle().stroke(Color.white.opacity(0.4), lineWidth: 1))
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }

                        // 数量 / 闪烁速度
                        designSection(title: "细节调节") {
                            VStack(spacing: 14) {
                                HStack {
                                    Text("挂饰数量 \(store.settings.ornamentCount)")
                                    Spacer()
                                    Slider(value: Binding(
                                        get: { Double(store.settings.ornamentCount) },
                                        set: { store.settings.ornamentCount = Int($0) }
                                    ), in: 0...24, step: 1)
                                    .tint(Theme.gold)
                                    .frame(width: 180)
                                }
                                HStack {
                                    Text("闪烁速度")
                                    Spacer()
                                    Slider(value: $store.settings.blinkSpeed, in: 0.2...2.0)
                                        .tint(Theme.gold)
                                        .frame(width: 180)
                                    Text(store.settings.blinkSpeed < 0.7 ? "慢" : store.settings.blinkSpeed < 1.4 ? "中" : "快")
                                        .frame(width: 24)
                                }
                            }
                            .font(.subheadline)
                            .foregroundStyle(.white.opacity(0.9))
                        }

                        Button { dismiss() } label: { Text("✦  保存设计").goldButtonStyle() }
                            .buttonStyle(.plain)
                    }
                    .padding(20)
                }
            }
            .navigationTitle("圣诞树自定义")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("返回") { dismiss() }.foregroundStyle(Theme.goldLight)
                }
            }
            .toolbarBackground(Theme.nightTop, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
    }

    private func designSection<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title).font(.headline).foregroundStyle(.white)
            content()
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .frostedCard()
    }

    private func shapeButton(_ shape: OrnamentShape) -> some View {
        let selected = store.settings.defaultShape == shape
        return Button { store.settings.defaultShape = shape } label: {
            VStack(spacing: 6) {
                Image(systemName: shape.systemImage)
                    .font(.title2)
                Text(shape.title).font(.subheadline)
            }
            .foregroundStyle(selected ? Color(red: 0.25, green: 0.16, blue: 0.05) : .white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(selected ? Theme.gold : Color.white.opacity(0.08))
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
        .buttonStyle(.plain)
    }
}
