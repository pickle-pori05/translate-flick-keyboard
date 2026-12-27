import SwiftUI

// アプリの画面：打つ言語と訳す言語を選ぶ設定と、使い方の説明（画面の文字は英語）
// Languages.swift と一緒に使う（TranslateFlick のターゲットにも入れる）

struct ContentView: View {
    @State private var input = Settings.inputID
    @State private var output = Settings.outputID

    /// 翻訳キーの使い方（記号、動き、説明）
    private let gestures: [(symbol: String, gesture: String, result: String)] = [
        ("hand.tap", "Tap", "Translate in a neutral tone"),
        ("arrow.up", "Flick up", "Polite tone"),
        ("arrow.down", "Flick down", "Casual tone"),
        ("speaker.wave.2", "Flick right", "Listen before you send"),
        ("arrow.turn.up.right", "Up or down, then right", "Listen to that tone"),
        ("arrow.uturn.left", "Flick left", "Back to what you typed"),
    ]

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Picker("I type in", selection: $input) {
                        ForEach(Languages.inputs) { Text($0.name).tag($0.id) }
                    }
                    HStack {
                        Spacer()
                        Image(systemName: "arrow.down")
                            .foregroundStyle(.secondary)
                            .accessibilityHidden(true)
                        Spacer()
                    }
                    Picker("Translate into", selection: $output) {
                        ForEach(Languages.outputs) { Text($0.name).tag($0.id) }
                    }
                } header: {
                    Text("Languages")
                } footer: {
                    Text("Close and reopen the keyboard to apply. Pick the same language twice to change only the tone.")
                }

                Section {
                    TranslateKeyPicture()
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                    ForEach(gestures, id: \.gesture) { item in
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
                    Text("The translate key")
                } footer: {
                    Text("While you type, the translation appears in the line above the keys. Touch and hold a word in that line to see its meaning and hear it.")
                }

                Section("Set up the keyboard") {
                    Text("Settings → General → Keyboard → Keyboards → Add New Keyboard → TranslateFlick. Then tap TranslateFlick and turn on Allow Full Access.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("TranslateFlick")
            .onChange(of: input) { _, id in Settings.inputID = id }
            .onChange(of: output) { _, id in Settings.outputID = id }
        }
    }
}

/// 翻訳キーの絵：真ん中に青いキー、上下左右に弾いた時の動き
struct TranslateKeyPicture: View {
    var body: some View {
        Grid(horizontalSpacing: 10, verticalSpacing: 8) {
            GridRow {
                Color.clear.gridCellUnsizedAxes([.horizontal, .vertical])
                hint("arrow.up", "Polite")
                Color.clear.gridCellUnsizedAxes([.horizontal, .vertical])
            }
            GridRow {
                hint("arrow.uturn.left", "Undo")
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color(red: 0.12, green: 0.31, blue: 0.85))
                    .frame(width: 72, height: 56)
                    .overlay(Image(systemName: "translate").font(.title2.weight(.semibold)).foregroundStyle(.white))
                    .shadow(color: .black.opacity(0.2), radius: 1, y: 1)
                hint("speaker.wave.2.fill", "Listen")
            }
            GridRow {
                Color.clear.gridCellUnsizedAxes([.horizontal, .vertical])
                hint("arrow.down", "Casual")
                Color.clear.gridCellUnsizedAxes([.horizontal, .vertical])
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("The translate key: flick up for polite, down for casual, right to listen, left to undo")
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
