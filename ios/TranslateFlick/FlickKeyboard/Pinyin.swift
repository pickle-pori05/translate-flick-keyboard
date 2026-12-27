//  Pinyin.swift  （FlickKeyboard に入れる）
//
//  ピンイン → 漢字の候補。iPhoneのピンイン入力と同じように、
//  「woxiangqu」なら、1つ目に文全体（我想去）、そのあとに単語（我想、我…）を出す。
//
//  辞書は pinyin.txt（FlickKeyboard に入れる）。1行が「ピンイン<TAB>漢字,回数;漢字,回数;…」。
//  元は rime-pinyin-simp（Apache License 2.0、pinyin-LICENSE.txt）。

import Foundation

final class Pinyin {
    private var words: [String: [(text: String, count: Int)]] = [:]
    private var keys: [String] = []   // 並べたピンイン（打ちかけの続きを探すため）
    private var total = 1.0

    /// pinyin.txt を読む。なければ nil
    static func load() -> Pinyin? {
        guard let url = Bundle.main.url(forResource: "pinyin", withExtension: "txt"),
              let text = try? String(contentsOf: url, encoding: .utf8) else { return nil }
        let p = Pinyin()
        var sum = 0
        for line in text.split(separator: "\n") {
            guard let tab = line.firstIndex(of: "\t") else { continue }
            let key = String(line[..<tab])
            var list: [(String, Int)] = []
            for item in line[line.index(after: tab)...].split(separator: ";") {
                guard let comma = item.lastIndex(of: ","), let n = Int(item[item.index(after: comma)...]) else { continue }
                list.append((String(item[..<comma]), n))
                sum += n
            }
            p.words[key] = list
            p.keys.append(key)
        }
        p.keys.sort()
        p.total = Double(max(sum, 1))
        return p.keys.isEmpty ? nil : p
    }

    /// 候補。length は、その候補が使うピンインの文字数（残りは、続けて変換できる）
    func convert(_ input: String, max: Int = 30) -> [Converter.Word] {
        let s = input.lowercased()
        guard !s.isEmpty else { return [] }
        var out: [Converter.Word] = []
        var seen = Set<String>()
        func add(_ text: String, _ length: Int) {
            if out.count < max, seen.insert("\(text)|\(length)").inserted { out.append(Converter.Word(text: text, length: length)) }
        }
        if let whole = sentence(s) { add(whole, s.count) }
        for w in (words[s] ?? []).prefix(6) { add(w.text, s.count) }
        if words[s] == nil { for w in starting(with: s, 4) { add(w, s.count) } }
        // 前から短く区切った単語（我想 → 我）
        var n = s.count - 1
        while n > 0 && out.count < max {
            for w in (words[String(s.prefix(n))] ?? []).prefix(8) { add(w.text, n) }
            n -= 1
        }
        return out
    }

    /// 打ちかけのピンイン（nih → 你好）の、よく使う言葉
    private func starting(with p: String, _ n: Int) -> [String] {
        var lo = 0, hi = keys.count
        while lo < hi { let mid = (lo + hi) / 2; if keys[mid] < p { lo = mid + 1 } else { hi = mid } }
        var found: [(String, Int)] = []
        var i = lo
        while i < keys.count && i < lo + 3000 && keys[i].hasPrefix(p) {
            for w in (words[keys[i]] ?? []).prefix(2) { found.append((w.text, w.count)) }
            i += 1
        }
        return found.sorted { $0.1 > $1.1 }.prefix(n).map { $0.0 }
    }

    private func cost(_ count: Int) -> Double { -log(Double(count + 1) / total) }

    /// 文全体を、よく使う言葉のつながりで漢字にする（一番よく使われる区切り方）
    private func sentence(_ s: String) -> String? {
        let chars = Array(s)
        let n = chars.count
        var best: [(cost: Double, text: String)?] = Array(repeating: nil, count: n + 1)
        best[0] = (0, "")
        for i in 0..<n {
            guard let from = best[i] else { continue }
            for j in (i + 1)...min(n, i + 24) {
                guard let w = words[String(chars[i..<j])]?.first else { continue }
                let c = from.cost + cost(w.count)
                if best[j] == nil || c < best[j]!.cost { best[j] = (c, from.text + w.text) }
            }
        }
        if let done = best[n] { return done.text }
        // 最後が打ちかけ（woxiangq）なら、届いた所まで＋続きの予測
        for i in stride(from: n - 1, to: 0, by: -1) {
            if let part = best[i], let next = starting(with: String(chars[i...]), 1).first { return part.text + next }
        }
        return nil
    }
}
