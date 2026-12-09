import SwiftUI

// MARK: - 圣诞倒计时 + 点亮仪式：距 2026-12-25，每天点亮一盏灯
struct CountdownView: View {
    @EnvironmentObject var store: TreeStore
    @Environment(\.dismiss) private var dismiss

    @State private var justLit = false

    var body: some View {
        NavigationStack {
            ZStack {
                Theme.nightGradient.ignoresSafeArea()
                ScrollView {
                    VStack(spacing: 22) {
                        // 倒计时
                        VStack(spacing: 8) {
                            Text("🎄")
                                .font(.system(size: 44))
                            if store.daysToChristmas > 0 {
                                Text("\(store.daysToChristmas)")
                                    .font(.system(size: 64, weight: .bold, design: .serif))
                                    .foregroundStyle(Theme.goldLight)
                                Text("天后就是圣诞节")
                                    .font(.headline).foregroundStyle(.white)
                            } else {
                                Text("圣诞快乐！")
                                    .font(.system(size: 40, weight: .bold, design: .serif))
                                    .foregroundStyle(Theme.goldLight)
                                Text("愿你的每个心愿都被点亮")
                                    .font(.headline).foregroundStyle(.white)
                            }
                            Text("2026 年 12 月 25 日")
                                .font(.subheadline).foregroundStyle(.white.opacity(0.6))
                        }
                        .padding(24)
                        .frame(maxWidth: .infinity)
                        .frostedCard()

                        // 点亮仪式
                        VStack(alignment: .leading, spacing: 14) {
                            HStack {
                                Text("点亮仪式").font(.headline).foregroundStyle(.white)
                                Spacer()
                                Text("\(store.settings.litLights) / 25 盏")
                                    .font(.subheadline).bold().foregroundStyle(Theme.goldLight)
                            }
                            // 25 盏灯
                            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 5), spacing: 10) {
                                ForEach(0..<25) { index in
                                    Image(systemName: index < store.settings.litLights ? "lightbulb.fill" : "lightbulb")
                                        .font(.title3)
                                        .foregroundStyle(index < store.settings.litLights ? Theme.gold : Color.white.opacity(0.3))
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 8)
                                        .background(Color.white.opacity(0.06))
                                        .clipShape(RoundedRectangle(cornerRadius: 10))
                                }
                            }
                            Button {
                                if store.lightOne() {
                                    justLit = true
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { justLit = false }
                                }
                            } label: {
                                Text(justLit ? "✦  今天的灯已点亮" : store.canLightToday ? "✦  点亮今天的一盏灯" : "今天已经点亮过啦，明天再来")
                                    .goldButtonStyle()
                                    .opacity(store.canLightToday || justLit ? 1 : 0.55)
                            }
                            .buttonStyle(.plain)
                            .disabled(!store.canLightToday && !justLit)
                            Text("每天只能点亮一盏灯。点满 25 盏，圣诞夜整棵树都会为你闪耀。")
                                .font(.caption).foregroundStyle(.white.opacity(0.55))
                        }
                        .padding(16)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .frostedCard()

                        // 我的心愿
                        if !store.settings.myWish.isEmpty {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("藏在星星里的心愿").font(.headline).foregroundStyle(.white)
                                Text(store.settings.myWish)
                                    .font(.body).foregroundStyle(Theme.goldLight)
                            }
                            .padding(16)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .frostedCard()
                        }
                    }
                    .padding(20)
                }
            }
            .navigationTitle("圣诞倒计时")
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
}
