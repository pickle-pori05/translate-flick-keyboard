import SwiftUI

// アプリの画面：打つ言語と訳す言語を選ぶ設定と、使い方の説明
// 画面の文字は UIText.swift にある。右上の地球のボタンで、画面の言語を変えられる（最初はiPhoneの言語）
// Languages.swift と一緒に使う（TranslateFlick のターゲットにも入れる）

struct ContentView: View {
    @State private var input = Settings.inputID
    @State private var output = Settings.outputID
    @AppStorage("screenLanguage", store: Settings.store) private var ui = UIText.automatic   // 画面の言語（キーボードと共有）
    @State private var showUpgrade = false   // キーボードの「回数を増やす」から開いた時

    var body: some View {
        let t = UIText.texts(ui)
        // 翻訳キーの使い方（記号、動き、説明）
        let gestures: [(symbol: String, gesture: String, result: String)] = [
            ("hand.tap", t.tap, t.tapResult),
            ("arrow.up", t.up, t.upResult),
            ("arrow.down", t.down, t.downResult),
            ("speaker.wave.2", t.right, t.rightResult),
            ("arrow.turn.up.right", t.upRight, t.upRightResult),
            ("arrow.uturn.left", t.left, t.leftResult),
        ]
        NavigationStack {
            Form {
                Section {
                    Picker(t.typeIn, selection: $input) {
                        ForEach(Languages.inputs) { Text(UIText.languageName($0, in: ui)).tag($0.id) }
                    }
                    HStack {
                        Spacer()
                        Image(systemName: "arrow.down")
                            .foregroundStyle(.secondary)
                            .accessibilityHidden(true)
                        Spacer()
                    }
                    Picker(t.translateInto, selection: $output) {
                        ForEach(Languages.outputs) { Text(UIText.languageName($0, in: ui)).tag($0.id) }
                    }
                } header: {
                    Text(t.languages)
                } footer: {
                    Text(t.apply)
                }

                Section {
                    TranslateKeyPicture(texts: t)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                    ForEach(gestures, id: \.symbol) { item in
                        HStack(spacing: 12) {
                            Image(systemName: item.symbol)
                                .frame(width: 24)
                                .foregroundStyle(.blue)
                                .accessibilityHidden(true)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(item.gesture).font(.body.weight(.semibold))
                                Text(item.result).font(.subheadline).foregroundStyle(.secondary)
                            }
                        }
                        .accessibilityElement(children: .combine)
                    }
                } header: {
                    Text(t.key)
                } footer: {
                    Text(t.keyFooter)
                }

                Section(t.setup) {
                    Text(t.setupSteps)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("TranslateFlick")
            .toolbar {
                // 右上：画面の言語を選ぶ
                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        Picker(t.screenLanguage, selection: $ui) {
                            ForEach(UIText.codes, id: \.self) { Text(UIText.ownName($0)).tag($0) }
                        }
                    } label: {
                        Label(t.screenLanguage, systemImage: "globe")
                    }
                }
            }
            // キーボードの「回数を増やす」は translateflick://upgrade でアプリを開く
            .onOpenURL { url in if url.host == "upgrade" { showUpgrade = true } }
            .sheet(isPresented: $showUpgrade) { UpgradeView(texts: t) }
            .onChange(of: input) { _, id in Settings.inputID = id }
            .onChange(of: output) { _, id in Settings.outputID = id }
        }
        // 画面全体の向き（layoutDirection）は変えない。変えると、アラビア語の後に字が左右反転したまま残るため。
        // アラビア語の文は、文字そのものが右から左に並ぶ
    }
}

/// 回数を増やす画面（購入）。支払い（Appleのアプリ内課金）は、サーバーを作る時に足す
struct UpgradeView: View {
    let texts: UIText.Texts
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 18) {
            Spacer()
            Image(systemName: "sparkles")
                .font(.system(size: 48))
                .foregroundStyle(.blue)
                .accessibilityHidden(true)
            Text(texts.upgradeTitle)
                .font(.title2.weight(.bold))
                .multilineTextAlignment(.center)
            Text(texts.upgradeBody)
                .font(.body)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            Spacer()
            // あとで：ここで StoreKit の購入を始める
            Button {} label: {
                Text(texts.upgradeSoon).frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .disabled(true)
            Button(texts.close) { dismiss() }
        }
        .padding(24)
        .presentationDetents([.medium, .large])
    }
}

/// 翻訳キーの絵：真ん中に青いキー、上下左右に弾いた時の動き
struct TranslateKeyPicture: View {
    let texts: UIText.Texts

    var body: some View {
        Grid(horizontalSpacing: 10, verticalSpacing: 8) {
            GridRow {
                Color.clear.gridCellUnsizedAxes([.horizontal, .vertical])
                hint("arrow.up", texts.polite)
                Color.clear.gridCellUnsizedAxes([.horizontal, .vertical])
            }
            GridRow {
                hint("arrow.uturn.left", texts.undo)
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color(red: 0.12, green: 0.31, blue: 0.85))
                    .frame(width: 72, height: 56)
                    .overlay(Image(systemName: "translate").font(.title2.weight(.semibold)).foregroundStyle(.white))
                    .shadow(color: .black.opacity(0.2), radius: 1, y: 1)
                hint("speaker.wave.2.fill", texts.listen)
            }
            GridRow {
                Color.clear.gridCellUnsizedAxes([.horizontal, .vertical])
                hint("arrow.down", texts.casual)
                Color.clear.gridCellUnsizedAxes([.horizontal, .vertical])
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(texts.pictureLabel)
    }

    private func hint(_ symbol: String, _ text: String) -> some View {
        VStack(spacing: 2) {
            Image(systemName: symbol).foregroundStyle(.blue)
            Text(text).font(.caption.weight(.medium)).foregroundStyle(.secondary)
        }
        .frame(minWidth: 64)
    }
}

#Preview {
    ContentView()
}
