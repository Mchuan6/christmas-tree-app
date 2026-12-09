import SwiftUI

// MARK: - 点名字牌：弹出该人的心愿 / 祝福，可编辑、可删除
struct WishView: View {
    @EnvironmentObject var store: TreeStore
    @Environment(\.dismiss) private var dismiss
    var ornament: Ornament

    @State private var wish: String = ""
    @State private var showDeleteConfirm = false

    var body: some View {
        NavigationStack {
            ZStack {
                Theme.nightGradient.ignoresSafeArea()
                ScrollView {
                    VStack(spacing: 20) {
                        // 挂饰 + 名字
                        VStack(spacing: 10) {
                            OrnamentView(
                                ornament: ornament,
                                treeWidth: 300, treeHeight: 400,
                                interactive: false
                            )
                            .frame(height: 110)
                            Text(ornament.name)
                                .font(.system(size: 28, weight: .bold, design: .serif))
                                .foregroundStyle(Theme.goldLight)
                            Text("\(ornament.shape.title) · \(ornament.color.title) · \(ornament.tagStyle.title)名字牌")
                                .font(.caption).foregroundStyle(.white.opacity(0.6))
                            if ornament.hasPhoto {
                                Text("📷 这是一枚照片挂饰").font(.caption).foregroundStyle(.white.opacity(0.6))
                            }
                        }
                        .padding(20)
                        .frame(maxWidth: .infinity)
                        .frostedCard()

                        // 心愿
                        VStack(alignment: .leading, spacing: 12) {
                            Text("TA 的心愿 / 祝福").font(.headline).foregroundStyle(.white)
                            TextEditor(text: $wish)
                                .frame(minHeight: 110)
                                .scrollContentBackground(.hidden)
                                .padding(8)
                                .background(Color.white.opacity(0.08))
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                            Text("写下对 TA 的祝福，下次点开名字牌就能看到。")
                                .font(.caption).foregroundStyle(.white.opacity(0.55))
                        }
                        .padding(16)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .frostedCard()

                        Button { save() } label: { Text("保存心愿").goldButtonStyle() }
                            .buttonStyle(.plain)

                        Button(role: .destructive) { showDeleteConfirm = true } label: {
                            Label("从树上取下这个挂饰", systemImage: "trash")
                                .font(.subheadline)
                                .foregroundStyle(.red.opacity(0.9))
                                .padding(.vertical, 8)
                        }
                    }
                    .padding(20)
                }
            }
            .navigationTitle("心愿")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("关闭") { dismiss() }.foregroundStyle(Theme.goldLight)
                }
            }
            .toolbarBackground(Theme.nightTop, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .alert("确定取下吗？", isPresented: $showDeleteConfirm) {
                Button("取消", role: .cancel) {}
                Button("取下", role: .destructive) {
                    store.remove(ornament)
                    dismiss()
                }
            } message: {
                Text("「\(ornament.name)」的心愿也会一起删除。")
            }
        }
        .onAppear { wish = ornament.wish }
    }

    private func save() {
        var updated = ornament
        updated.wish = wish.trimmingCharacters(in: .whitespacesAndNewlines)
        store.update(updated)
        dismiss()
    }
}

// MARK: - 点树顶星星：许下我的心愿
struct StarWishView: View {
    @EnvironmentObject var store: TreeStore
    @Environment(\.dismiss) private var dismiss

    @State private var wish: String = ""
    @State private var saved = false

    var body: some View {
        NavigationStack {
            ZStack {
                Theme.nightGradient.ignoresSafeArea()
                VStack(spacing: 20) {
                    TreeStarView(size: 72)
                    Text("对着星星许个愿")
                        .font(.system(size: 24, weight: .bold, design: .serif))
                        .foregroundStyle(Theme.goldLight)
                    Text("你的心愿会藏在树顶的星星里，圣诞夜点亮它。")
                        .font(.subheadline).foregroundStyle(.white.opacity(0.7))
                        .multilineTextAlignment(.center)

                    TextEditor(text: $wish)
                        .frame(height: 120)
                        .scrollContentBackground(.hidden)
                        .padding(10)
                        .background(Color.white.opacity(0.08))
                        .clipShape(RoundedRectangle(cornerRadius: 14))

                    Button {
                        store.settings.myWish = wish.trimmingCharacters(in: .whitespacesAndNewlines)
                        saved = true
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.9) { dismiss() }
                    } label: {
                        Text(saved ? "✦  心愿已藏进星星" : "✦  许下心愿").goldButtonStyle()
                    }
                    .buttonStyle(.plain)
                    .disabled(wish.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)

                    if !store.settings.myWish.isEmpty {
                        Text("已许下的愿：\(store.settings.myWish)")
                            .font(.caption).foregroundStyle(.white.opacity(0.6))
                            .multilineTextAlignment(.center)
                    }
                    Spacer()
                }
                .padding(24)
            }
            .navigationTitle("许愿")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("关闭") { dismiss() }.foregroundStyle(Theme.goldLight)
                }
            }
            .toolbarBackground(Theme.nightTop, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
        .onAppear { wish = store.settings.myWish }
    }
}
