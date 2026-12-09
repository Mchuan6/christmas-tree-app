import SwiftUI

// MARK: - 摇一摇检测（UIKit 桥接：motionEnded）
private final class ShakeViewController: UIViewController {
    var onShake: (() -> Void)?
    override var canBecomeFirstResponder: Bool { true }
    override func motionEnded(_ motion: UIEvent.EventSubtype, with event: UIEvent?) {
        if motion == .motionShake { onShake?() }
        super.motionEnded(motion, with: event)
    }
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        becomeFirstResponder()
    }
}

private struct ShakeDetectorView: UIViewControllerRepresentable {
    var onShake: () -> Void
    func makeUIViewController(context: Context) -> ShakeViewController {
        let controller = ShakeViewController()
        controller.onShake = onShake
        return controller
    }
    func updateUIViewController(_ uiViewController: ShakeViewController, context: Context) {
        uiViewController.onShake = onShake
    }
}

// MARK: - 主界面（对应 UI 图 1：深蓝夜空 + 暖金灯串 + 名字木牌 + 底部三按钮）
struct ContentView: View {
    @EnvironmentObject var store: TreeStore

    @State private var showAdd = false
    @State private var showCustomize = false
    @State private var showShare = false
    @State private var showCountdown = false
    @State private var showStarWish = false
    @State private var selectedOrnament: Ornament? = nil
    @State private var snowBurst = 0
    @State private var showSnowToast = false

    var body: some View {
        ZStack {
            Theme.nightGradient.ignoresSafeArea()
            BokehView()

            VStack(spacing: 0) {
                // 标题区
                VStack(spacing: 6) {
                    Text(store.settings.treeName)
                        .font(.system(size: 30, weight: .bold, design: .serif))
                        .foregroundStyle(Theme.goldLight)
                    Button { showCountdown = true } label: {
                        HStack(spacing: 6) {
                            Image(systemName: "calendar")
                            if store.daysToChristmas > 0 {
                                Text("距圣诞还有 \(store.daysToChristmas) 天 · 已点亮 \(store.settings.litLights) 盏灯")
                            } else {
                                Text("圣诞快乐 · 已点亮 \(store.settings.litLights) 盏灯")
                            }
                            Image(systemName: "chevron.right").font(.caption)
                        }
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.85))
                        .padding(.horizontal, 14).padding(.vertical, 7)
                        .background(Capsule().fill(Color.white.opacity(0.10)))
                    }
                    .buttonStyle(.plain)
                    Text("暖冬之夜 · \(store.ornaments.count) 个心愿已挂上")
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.65))
                }
                .padding(.top, 8)

                // 圣诞树
                TreeView(
                    onSelectOrnament: { selectedOrnament = $0 },
                    onTapStar: { showStarWish = true }
                )
                .frame(maxWidth: 420, maxHeight: .infinity)
                .padding(.horizontal, 16)

                // 底部三按钮：添加 / 设计 / 分享
                HStack(spacing: 14) {
                    bottomButton(title: "添加", systemImage: "plus") { showAdd = true }
                    bottomButton(title: "设计", systemImage: "paintbrush") { showCustomize = true }
                    bottomButton(title: "分享", systemImage: "square.and.arrow.up") { showShare = true }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 8)

                // 灯光 / 飘雪开关
                HStack(spacing: 20) {
                    Toggle(isOn: $store.settings.lightsOn) {
                        Label("灯光", systemImage: "lightbulb.fill")
                    }
                    Toggle(isOn: $store.settings.snowfall) {
                        Label("飘雪", systemImage: "snowflake")
                    }
                    Button { triggerSnowBurst() } label: {
                        Label("摇一摇飘雪", systemImage: "wind.snow")
                    }
                }
                .font(.footnote)
                .foregroundStyle(.white.opacity(0.85))
                .toggleStyle(.switch)
                .tint(Theme.gold)
                .padding(.bottom, 16)
            }

            // 飘雪
            if store.settings.snowfall {
                SnowView(burst: snowBurst)
            }

            // 摇一摇飘雪提示
            if showSnowToast {
                Text("❄ 雪花纷飞")
                    .font(.subheadline).bold()
                    .foregroundStyle(.white)
                    .padding(.horizontal, 16).padding(.vertical, 8)
                    .background(Capsule().fill(Color.black.opacity(0.45)))
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                    .padding(.top, 120)
                    .transition(.opacity)
            }
        }
        .background(ShakeDetectorView { triggerSnowBurst() })
        .sheet(isPresented: $showAdd) { AddOrnamentView() }
        .sheet(isPresented: $showCustomize) { CustomizeView() }
        .sheet(isPresented: $showShare) { ShareView() }
        .sheet(isPresented: $showCountdown) { CountdownView() }
        .sheet(isPresented: $showStarWish) { StarWishView() }
        .sheet(item: $selectedOrnament) { ornament in
            WishView(ornament: ornament)
        }
    }

    private func bottomButton(title: String, systemImage: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: systemImage)
                    .font(.system(size: 24, weight: .medium))
                Text(title).font(.headline)
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .frostedCard(cornerRadius: 18)
        }
        .buttonStyle(.plain)
    }

    private func triggerSnowBurst() {
        snowBurst += 1
        withAnimation { showSnowToast = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.6) {
            withAnimation { showSnowToast = false }
        }
        // 2 秒后恢复正常雪量
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            snowBurst = max(0, snowBurst - 1)
        }
    }
}
