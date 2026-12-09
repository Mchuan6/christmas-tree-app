import SwiftUI
import PhotosUI

// MARK: - 挂名字（对应 UI 图 3：金色圆球 + 输入名字 + 选款式 + 照片挂饰）
struct AddOrnamentView: View {
    @EnvironmentObject var store: TreeStore
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var wish = ""
    @State private var shape: OrnamentShape = .bauble
    @State private var color: OrnamentColor = .gold
    @State private var tagStyle: NameTagStyle = .wooden
    @State private var selectedPhoto: PhotosPickerItem? = nil
    @State private var photoData: Data? = nil
    @State private var showNameError = false

    var body: some View {
        NavigationStack {
            ZStack {
                Theme.nightGradient.ignoresSafeArea()
                ScrollView {
                    VStack(spacing: 20) {
                        // 预览：正在编辑的挂饰
                        VStack(spacing: 8) {
                            Text("正在编辑挂饰")
                                .font(.subheadline).foregroundStyle(.white.opacity(0.7))
                            ZStack {
                                Circle()
                                    .fill(
                                        RadialGradient(colors: [color.color.opacity(0.9), color.color, color.color.opacity(0.5)], center: UnitPoint(x: 0.35, y: 0.3), startRadius: 4, endRadius: 90)
                                    )
                                    .frame(width: 150, height: 150)
                                    .shadow(color: color.color.opacity(0.6), radius: 16)
                                if let data = photoData, let image = UIImage(data: data) {
                                    Image(uiImage: image)
                                        .resizable().scaledToFill()
                                        .frame(width: 110, height: 110).clipShape(Circle())
                                } else {
                                    Image(systemName: shape.systemImage)
                                        .font(.system(size: 44))
                                        .foregroundStyle(Color.white.opacity(0.95))
                                }
                            }
                            Text("挂饰将挂在圣诞树上，名字将以金色字样展示")
                                .font(.caption).foregroundStyle(.white.opacity(0.6))
                        }
                        .padding(20)
                        .frame(maxWidth: .infinity)
                        .frostedCard()

                        // 输入名字 + 心愿
                        VStack(alignment: .leading, spacing: 12) {
                            Text("输入名字").font(.headline).foregroundStyle(.white)
                            TextField("比如：小雪、爸爸、妈妈", text: $name)
                                .textFieldStyle(.roundedBorder)
                                .textInputAutocapitalization(.never)
                            if showNameError {
                                Text("请先输入一个名字").font(.caption).foregroundStyle(.red)
                            }
                            Text("心愿 / 祝福（可选，点名字牌可以看到）")
                                .font(.headline).foregroundStyle(.white)
                            TextField("比如：圣诞快乐，身体健康", text: $wish, axis: .vertical)
                                .textFieldStyle(.roundedBorder)
                                .lineLimit(3)
                        }
                        .padding(16)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .frostedCard()

                        // 照片挂饰
                        VStack(alignment: .leading, spacing: 12) {
                            Text("照片挂饰（可选）").font(.headline).foregroundStyle(.white)
                            PhotosPicker(selection: $selectedPhoto, matching: .images) {
                                Label(photoData == nil ? "从相册选一张照片放进圆球" : "已选照片 · 点我更换", systemImage: "photo")
                                    .font(.subheadline).bold()
                                    .foregroundStyle(Theme.goldLight)
                                    .padding(.vertical, 10)
                                    .frame(maxWidth: .infinity)
                                    .background(Color.white.opacity(0.08))
                                    .clipShape(RoundedRectangle(cornerRadius: 12))
                            }
                            .buttonStyle(.plain)
                            .onChange(of: selectedPhoto) { _, item in
                                Task {
                                    guard let item else { return }
                                    if let data = try? await item.loadTransferable(type: Data.self),
                                       let image = UIImage(data: data) {
                                        // 压缩到边长 480，避免 UserDefaults 存太大
                                        photoData = image.jpegData(compressionQuality: 0.7).flatMap { _ in
                                            resizedJPEG(image, maxEdge: 480)
                                        }
                                    }
                                }
                            }
                            if photoData != nil {
                                Button("移除照片", role: .destructive) { photoData = nil; selectedPhoto = nil }
                                    .font(.footnote)
                            }
                        }
                        .padding(16)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .frostedCard()

                        // 选择挂饰款式
                        VStack(alignment: .leading, spacing: 12) {
                            Text("选择挂饰款式").font(.headline).foregroundStyle(.white)
                            HStack(spacing: 12) {
                                ForEach(OrnamentShape.allCases) { item in
                                    Button { shape = item } label: {
                                        VStack(spacing: 6) {
                                            Image(systemName: item.systemImage).font(.title2)
                                            Text(item.title).font(.caption)
                                        }
                                        .foregroundStyle(shape == item ? Color(red: 0.25, green: 0.16, blue: 0.05) : .white)
                                        .frame(maxWidth: .infinity).padding(.vertical, 12)
                                        .background(shape == item ? Theme.gold : Color.white.opacity(0.08))
                                        .clipShape(RoundedRectangle(cornerRadius: 12))
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                            HStack(spacing: 12) {
                                ForEach(OrnamentColor.allCases) { item in
                                    Button { color = item } label: {
                                        Circle().fill(item.color)
                                            .frame(width: 36, height: 36)
                                            .overlay {
                                                if color == item {
                                                    Image(systemName: "checkmark").font(.caption).bold()
                                                        .foregroundStyle(item.textColor)
                                                }
                                            }
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                            HStack(spacing: 8) {
                                ForEach(NameTagStyle.allCases) { item in
                                    Button { tagStyle = item } label: {
                                        Text(item.title)
                                            .font(.caption).bold()
                                            .foregroundStyle(tagStyle == item ? Color(red: 0.25, green: 0.16, blue: 0.05) : .white)
                                            .padding(.horizontal, 12).padding(.vertical, 8)
                                            .background(tagStyle == item ? Theme.gold : Color.white.opacity(0.08))
                                            .clipShape(Capsule())
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                        .padding(16)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .frostedCard()

                        Button { save() } label: { Text("✦  挂到树上").goldButtonStyle() }
                            .buttonStyle(.plain)
                        Text("完成后可拖动至树上任意位置")
                            .font(.caption).foregroundStyle(.white.opacity(0.55))
                    }
                    .padding(20)
                }
            }
            .navigationTitle("挂名挂饰")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("取消") { dismiss() }.foregroundStyle(Theme.goldLight)
                }
            }
            .toolbarBackground(Theme.nightTop, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
        .onAppear {
            shape = store.settings.defaultShape
            color = store.settings.defaultColor
            tagStyle = store.settings.defaultTagStyle
        }
    }

    private func save() {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { showNameError = true; return }
        let position = store.randomPosition()
        store.add(Ornament(
            name: trimmed,
            wish: wish.trimmingCharacters(in: .whitespacesAndNewlines),
            shape: shape,
            color: color,
            tagStyle: tagStyle,
            x: position.x, y: position.y,
            photoData: photoData
        ))
        dismiss()
    }

    private func resizedJPEG(_ image: UIImage, maxEdge: CGFloat) -> Data? {
        let scale = min(1, maxEdge / max(image.size.width, image.size.height))
        let size = CGSize(width: image.size.width * scale, height: image.size.height * scale)
        let renderer = UIGraphicsImageRenderer(size: size)
        let resized = renderer.image { _ in image.draw(in: CGRect(origin: .zero, size: size)) }
        return resized.jpegData(compressionQuality: 0.75)
    }
}
