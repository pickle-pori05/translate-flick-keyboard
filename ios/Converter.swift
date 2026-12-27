import Foundation

/// かな漢字変換。辞書は Mozc（オープンソース）を小さくしたもの。打った文は端末の外に出ない。
/// FlickKeyboard に dict.txt と conn.txt を入れて使う（GitHub の web フォルダにあるもの）
final class Converter {
    struct Word {
        let text: String
        let length: Int   // 読みの何文字分を変えるか
    }

    private struct Entry {
        let text: String
        let left: Int
        let right: Int
        let cost: Int
        let head: Bool    // 文節の頭になれる言葉か
    }

    private struct Node {
        let text: String
        let left: Int
        let right: Int
        let cost: Int
        let head: Bool
        let end: Int
        var best = 0
        var next = -1
    }

    private let dict: Data
    private var lines: [Int] = []     // 各行の頭の位置。最後は終わりの印
    private var conn: [UInt8] = []    // 言葉のつながりやすさ（1000 × 1000）
    private let size = 1000
    private let edge = 0
    private var memo: [[UInt8]: [Entry]] = [:]

    static func load() -> Converter? {
        guard let d = Bundle.main.url(forResource: "dict", withExtension: "txt"),
              let c = Bundle.main.url(forResource: "conn", withExtension: "txt") else { return nil }
        return Converter(dict: d, conn: c)
    }

    init?(dict dictURL: URL, conn connURL: URL) {
        // 辞書はメモリに読み込まず、ファイルのまま使う（キーボードは使えるメモリが小さいため）
        guard let d = try? Data(contentsOf: dictURL, options: .alwaysMapped),
              let c = try? Data(contentsOf: connURL) else { return nil }
        dict = d
        lines = Converter.lineStarts(d)
        conn = Converter.costs(c)
        guard conn.count >= size * size, lines.count > 1 else { return nil }
    }

    // MARK: 読み込み

    private static func lineStarts(_ data: Data) -> [Int] {
        data.withUnsafeBytes { (raw: UnsafeRawBufferPointer) -> [Int] in
            var starts = [0]
            guard let base = raw.baseAddress else { return starts }
            let count = raw.count
            var p = 0
            while p < count, let hit = memchr(base + p, 10, count - p) {
                let q = base.distance(to: UnsafeRawPointer(hit))
                starts.append(q + 1)
                p = q + 1
            }
            if starts[starts.count - 1] >= count {
                starts[starts.count - 1] = count + 1
            } else {
                starts.append(count + 1)
            }
            return starts
        }
    }

    /// conn.txt は、1文字が1つの値（文字の番号 − 35）
    private static func costs(_ data: Data) -> [UInt8] {
        var out: [UInt8] = []
        out.reserveCapacity(1_000_000)
        data.withUnsafeBytes { (raw: UnsafeRawBufferPointer) in
            var i = 0
            let n = raw.count
            while i < n {
                let b = raw[i]
                if b == 10 || b == 13 {
                    i += 1
                    continue
                }
                var value = Int(b)
                if b >= 0x80, i + 1 < n {
                    value = (Int(b & 0x1F) << 6) | Int(raw[i + 1] & 0x3F)
                    i += 2
                } else {
                    i += 1
                }
                out.append(UInt8(clamping: value - 35))
            }
        }
        return out
    }

    // MARK: 辞書を引く

    private var count: Int { lines.count - 1 }

    private func cost(_ right: Int, _ left: Int) -> Int {
        Int(conn[right * size + left]) * 4
    }

    /// i 行目の読みと q を比べる
    private func compare(_ i: Int, _ q: [UInt8], _ p: UnsafeRawBufferPointer) -> Int {
        var a = lines[i]
        let end = lines[i + 1] - 1
        var j = 0
        while true {
            let k: UInt8? = a < end && p[a] != 9 ? p[a] : nil
            let x: UInt8? = j < q.count ? q[j] : nil
            switch (k, x) {
            case (nil, nil): return 0
            case (nil, _): return -1
            case (_, nil): return 1
            case let (k?, x?):
                if k != x { return k < x ? -1 : 1 }
            }
            a += 1
            j += 1
        }
    }

    private func lower(_ q: [UInt8], _ p: UnsafeRawBufferPointer) -> Int {
        var a = 0, b = count
        while a < b {
            let m = (a + b) / 2
            if compare(m, q, p) < 0 { a = m + 1 } else { b = m }
        }
        return a
    }

    private func startsWith(_ i: Int, _ q: [UInt8], _ p: UnsafeRawBufferPointer) -> Bool {
        let start = lines[i], end = lines[i + 1] - 1
        for j in 0..<q.count {
            let a = start + j
            if a >= end || p[a] == 9 || p[a] != q[j] { return false }
        }
        return true
    }

    private func readingAt(_ i: Int, _ p: UnsafeRawBufferPointer) -> String {
        var a = lines[i]
        let end = lines[i + 1] - 1
        while a < end && p[a] != 9 { a += 1 }
        return String(decoding: p[lines[i]..<a], as: UTF8.self)
    }

    private func read(_ i: Int, _ reading: String, _ p: UnsafeRawBufferPointer) -> [Entry] {
        let start = lines[i] + reading.utf8.count + 1
        let end = lines[i + 1] - 1
        guard start < end else { return [] }
        let text = String(decoding: p[start..<end], as: UTF8.self)
        return text.split(separator: ";").compactMap { part in
            let f = part.split(separator: ",", omittingEmptySubsequences: false)
            guard f.count >= 4, let l = Int(f[1], radix: 36), let r = Int(f[2], radix: 36),
                  let c = Int(f[3], radix: 36) else { return nil }
            let word = f[0].isEmpty ? reading : f[0] == "*" ? Converter.katakana(reading) : String(f[0])
            return Entry(text: word, left: l, right: r, cost: c, head: f.count > 4 && f[4] == "1")
        }
    }

    private func entries(_ reading: String) -> [Entry] {
        let q = Array(reading.utf8)
        if let saved = memo[q] { return saved }
        let found: [Entry] = dict.withUnsafeBytes { p in
            let i = lower(q, p)
            return i < count && compare(i, q, p) == 0 ? read(i, reading, p) : []
        }
        if memo.count > 6000 { memo.removeAll() }
        memo[q] = found
        return found
    }

    // MARK: 変換

    private static func string(_ s: ArraySlice<Unicode.Scalar>) -> String {
        var view = String.UnicodeScalarView()
        view.append(contentsOf: s)
        return String(view)
    }

    private static func isKana(_ s: Unicode.Scalar) -> Bool {
        (0x3041...0x3096).contains(s.value) || s.value == 0x30FC
    }

    static func katakana(_ text: String) -> String {
        var view = String.UnicodeScalarView()
        for s in text.unicodeScalars {
            if (0x3041...0x3096).contains(s.value), let k = Unicode.Scalar(s.value + 0x60) { view.append(k) } else { view.append(s) }
        }
        return String(view)
    }

    private func lattice(_ t: [Unicode.Scalar]) -> (nodes: [Node], starts: [[Int]]) {
        let n = t.count
        var nodes: [Node] = []
        var at = Array(repeating: [Int](), count: n)
        for i in 0..<n {
            for k in 1...min(14, n - i) {
                for e in entries(Converter.string(t[i..<(i + k)])) {
                    at[i].append(nodes.count)
                    nodes.append(Node(text: e.text, left: e.left, right: e.right, cost: e.cost, head: e.head, end: i + k))
                }
            }
            // 辞書にない並びは、そのまま通す
            var k = 1
            if !Converter.isKana(t[i]) {
                while i + k < n && !Converter.isKana(t[i + k]) { k += 1 }
            }
            at[i].append(nodes.count)
            nodes.append(Node(text: Converter.string(t[i..<(i + k)]), left: edge, right: edge,
                              cost: k > 1 || !Converter.isKana(t[i]) ? 300 : 900, head: true, end: i + k))
        }
        for i in stride(from: n - 1, through: 0, by: -1) {
            for x in at[i] {
                let node = nodes[x]
                if node.end == n {
                    nodes[x].best = cost(node.right, edge)
                    continue
                }
                var best = Int.max, next = -1
                for y in at[node.end] {
                    let v = cost(node.right, nodes[y].left) + nodes[y].cost + nodes[y].best
                    if v < best {
                        best = v
                        next = y
                    }
                }
                nodes[x].best = best
                nodes[x].next = next
            }
        }
        return (nodes, at)
    }

    /// 最初の文節だけ（「明日」だけ選ぶ時など）
    private func phrase(_ x: Int, _ nodes: [Node]) -> (text: String, end: Int) {
        var text = nodes[x].text, end = nodes[x].end, next = nodes[x].next, head = nodes[x].head
        while next != -1 && !(nodes[next].head && head) {
            if nodes[next].head { head = true }
            text += nodes[next].text
            end = nodes[next].end
            next = nodes[next].next
        }
        return (text, end)
    }

    func convert(_ text: String, max: Int = 24) -> [Word] {
        let t = Array(text.unicodeScalars)
        guard !t.isEmpty else { return [] }
        let (nodes, at) = lattice(t)
        let score = { (x: Int) in self.cost(self.edge, nodes[x].left) + nodes[x].cost + nodes[x].best }
        let starts = at[0].sorted { score($0) < score($1) }

        var out: [Word] = []
        var seen = Set<String>()
        func add(_ s: String, _ length: Int) {
            let key = "\(s)\t\(length)"
            if !s.isEmpty && !seen.contains(key) {
                seen.insert(key)
                out.append(Word(text: s, length: length))
            }
        }
        var best = "", x = starts.first ?? -1
        while x != -1 {
            best += nodes[x].text
            x = nodes[x].next
        }
        add(best, t.count)
        if t.count <= 8 {
            for p in predict(text, 4) where out.count < 4 { add(p, t.count) }
        }
        for x in starts {
            let p = phrase(x, nodes)
            add(p.text, p.end)
            if out.count >= max - 2 { break }
        }
        add(text, t.count)
        add(Converter.katakana(text), t.count)
        return out
    }

    /// 打った読みで始まる言葉（「よや」→「予約」など）
    private func predict(_ text: String, _ n: Int) -> [String] {
        let q = Array(text.utf8), length = text.unicodeScalars.count
        guard length >= 2 else { return [] }
        return dict.withUnsafeBytes { p -> [String] in
            var found: [(Int, String)] = []
            var i = lower(q, p), k = 0
            while i < count && k < 4000 && startsWith(i, q, p) {
                let reading = readingAt(i, p)
                if reading.utf8.count != q.count {
                    for e in read(i, reading, p).prefix(2) where e.head {
                        found.append((e.cost + (reading.unicodeScalars.count - length) * 12, e.text))
                    }
                }
                i += 1
                k += 1
            }
            return found.sorted { $0.0 < $1.0 }.prefix(n).filter { $0.0 < 420 }.map(\.1)
        }
    }
}
