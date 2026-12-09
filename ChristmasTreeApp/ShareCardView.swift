import SwiftUI

// MARK: - 分享贺卡内容（ImageRenderer 渲染用：不含交互按钮的纯画面）
struct ShareCardContent: View {
    @EnvironmentObject var store: TreeStore

    var body: some View {
        ZStack {
            Theme.nightGradient
            BokehView()
            VStack(spacing: 12) {
                Text("Merry Christmas")
                    .font(.system(size: 26, weight: .bold, design: .serif))
                    .foregroundStyle(Theme.goldLight)
                Text(store.settings.treeName)
                    .font(.system(size: 20, weight: .semibold, design: .serif))
                    .foregroundStyle(.white)
                TreeView(interactive: false)
                    .frame(height: 380)
                if !store.ornaments.isEmpty {
                    Text(store.ornaments.map { $0.name }.joined(separator: " · "))
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.85))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 24)
                }
                if !store.settings.myWish.isEmpty {
                    Text("“\(store.settings.myWish)”")
                        .font(.caption).italic()
                        .foregroundStyle(Theme.champagne)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 24)
                }
                Text("2026 圣诞 · 来自我的圣诞树")
                    .font(.caption).foregroundStyle(.white.opacity(0.6))
            }
            .padding(28)
            if store.settings.snowfall {
                SnowView(count: 50)
            }
        }
        .frame(width: 390, height: 700)
    }
}

// MARK: - 分享页：生成贺卡 / 壁纸图片，用 ShareLink 分享
struct ShareView: View {
    @EnvironmentObject var store: TreeStore
    @Environment(\.dismiss) private var dismiss

    @State private var renderedImage: UIImage? = nil
    @State private var isRendering = false

    var body: some View {
        NavigationStack {
            ZStack {
                Theme.nightGradient.ignoresSafeArea()
                ScrollView {
                    VStack(spacing: 20) {
                        if let image = renderedImage {
                            Image(uiImage: image)
                                .resizable()
                                .scaledToFit()
                                .frame(maxHeight: 520)
                                .clipShape(RoundedRectangle(cornerRadius: 18))
                                .shadow(color: .black.opacity(0.4), radius: 12)
                        } else {
                            ShareCardContent()
                                .frame(height: 520)
                                .clipShape(RoundedRectangle(cornerRadius: 18))
                                .shadow(color: .black.opacity(0.4), radius: 12)
                            Text("点下方按钮生成一张可以分享的贺卡图片")
                                .font(.caption).foregroundStyle(.white.opacity(0.6))
                        }

                        Button {
                            renderCard()
                        } label: {
                            Text(isRendering ? "正在生成…" : "✦  生成圣诞贺卡").goldButtonStyle()
                        }
                        .buttonStyle(.plain)
                        .disabled(isRendering)

                        if let image = renderedImage {
                            ShareLink(item: Image(uiImage: image), preview: SharePreview("我的圣诞树贺卡", image: Image(uiImage: image))) {
                                Label("分享贺卡", systemImage: "square.and.arrow.up")
                                    .font(.headline)
                                    .foregroundStyle(.white)
                                    .padding(.vertical, 14)
                                    .frame(maxWidth: .infinity)
                                    .background(Color.white.opacity(0.12))
                                    .clipShape(RoundedRectangle(cornerRadius: 16))
                            }
                            .buttonStyle(.plain)
                            Text("可发给家人朋友，或保存为手机壁纸。")
                                .font(.caption).foregroundStyle(.white.opacity(0.55))
                        }
                    }
                    .padding(20)
                }
            }
            .navigationTitle("分享")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("关闭") { dismiss() }.foregroundStyle(Theme.goldLight)
                }
            }
            .toolbarBackground(Theme.nightTop, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
    }

    @MainActor
    private func renderCard() {
        isRendering = true
        // ImageRenderer 必须在主线程调用；渲染 ShareCardContent（390×700）
        let renderer = ImageRenderer(content: ShareCardContent().environmentObject(store))
        renderer.scale = 2.0
        renderedImage = renderer.uiImage
        isRendering = false
    }
}
