import Foundation

// ハングルの組み立て（ㄱ + ㅏ → 가、가 + ㄴ → 간 など）
// 韓国語の「두벌식」キーボードと同じ動き。FlickKeyboard に入れる。

struct Hangul {
    static let initials: [Character] = Array("ㄱㄲㄴㄷㄸㄹㅁㅂㅃㅅㅆㅇㅈㅉㅊㅋㅌㅍㅎ")
    static let vowels: [Character] = Array("ㅏㅐㅑㅒㅓㅔㅕㅖㅗㅘㅙㅚㅛㅜㅝㅞㅟㅠㅡㅢㅣ")
    static let finals: [Character] = Array("ㄱㄲㄳㄴㄵㄶㄷㄹㄺㄻㄼㄽㄾㄿㅀㅁㅂㅄㅅㅆㅇㅈㅊㅋㅌㅍㅎ")   // 前に「なし」がある

    /// 2つの母音で1つになるもの（ㅗ + ㅏ → ㅘ）
    static let vowelPairs: [String: Character] = [
        "ㅗㅏ": "ㅘ", "ㅗㅐ": "ㅙ", "ㅗㅣ": "ㅚ", "ㅜㅓ": "ㅝ", "ㅜㅔ": "ㅞ", "ㅜㅣ": "ㅟ", "ㅡㅣ": "ㅢ",
    ]
    /// 2つの子音で1つのパッチムになるもの（ㄹ + ㄱ → ㄺ）
    static let finalPairs: [String: Character] = [
        "ㄱㅅ": "ㄳ", "ㄴㅈ": "ㄵ", "ㄴㅎ": "ㄶ", "ㄹㄱ": "ㄺ", "ㄹㅁ": "ㄻ", "ㄹㅂ": "ㄼ", "ㄹㅅ": "ㄽ",
        "ㄹㅌ": "ㄾ", "ㄹㅍ": "ㄿ", "ㄹㅎ": "ㅀ", "ㅂㅅ": "ㅄ",
    ]
    /// 大文字キーで変わる字母
    static let shifted: [String: String] = ["ㅂ": "ㅃ", "ㅈ": "ㅉ", "ㄷ": "ㄸ", "ㄱ": "ㄲ", "ㅅ": "ㅆ", "ㅐ": "ㅒ", "ㅔ": "ㅖ"]

    /// 字母の並び。英語キーボードと同じ位置に置く
    static let rows = ["ㅂㅈㄷㄱㅅㅛㅕㅑㅐㅔ", "ㅁㄴㅇㄹㅎㅗㅓㅏㅣ", "ㅋㅌㅊㅍㅠㅜㅡ"]

    // いま組み立て中の1文字
    private var initial: Character?
    private var vowel: Character?
    private var coda: Character?   // パッチム

    var active: Bool { initial != nil || vowel != nil }

    mutating func reset() {
        initial = nil
        vowel = nil
        coda = nil
    }

    private static func syllable(_ i: Character?, _ v: Character?, _ f: Character?) -> String {
        if let i, let v, let a = initials.firstIndex(of: i), let b = vowels.firstIndex(of: v) {
            let c = f.flatMap { finals.firstIndex(of: $0) }.map { $0 + 1 } ?? 0
            if let s = Unicode.Scalar(0xAC00 + (a * 21 + b) * 28 + c) { return String(Character(s)) }
        }
        return [i, v, f].compactMap { $0 }.map(String.init).joined()
    }

    private var current: String { Hangul.syllable(initial, vowel, coda) }

    /// 字母を1つ打つ。戻り値は「消す文字の数」と「入れる文字」
    mutating func type(_ x: Character) -> (remove: Int, add: String) {
        if Hangul.vowels.contains(x) {
            switch (initial, vowel, coda) {
            case (nil, nil, _):
                vowel = x
                return (0, current)
            case (_?, nil, _):                       // ㄱ + ㅏ → 가
                vowel = x
                return (1, current)
            case (_, let v?, nil):
                if let pair = Hangul.vowelPairs["\(v)\(x)"] {   // 고 + ㅏ → 과
                    vowel = pair
                    return (1, current)
                }
                reset()
                vowel = x
                return (0, current)
            case (let i, let v?, let f?):            // 간 + ㅏ → 가나（パッチムが次の文字に移る）
                var keep: Character?
                var moved = f
                if let split = Hangul.finalPairs.first(where: { $0.value == f })?.key, split.count == 2 {
                    keep = split.first
                    moved = split.last!
                }
                let before = Hangul.syllable(i, v, keep)
                initial = moved
                vowel = x
                coda = nil
                return (1, before + current)
            }
        }
        // 子音
        switch (initial, vowel, coda) {
        case (_?, _?, nil) where Hangul.finals.contains(x):   // 가 + ㄴ → 간
            coda = x
            return (1, current)
        case (_?, _?, let f?):
            if let pair = Hangul.finalPairs["\(f)\(x)"] {     // 갈 + ㄱ → 갉
                coda = pair
                return (1, current)
            }
        default:
            break
        }
        reset()
        initial = x
        return (0, current)
    }

    /// 削除を1回。組み立て中なら、字母を1つずつ消す（간 → 가 → ㄱ）
    mutating func back() -> (remove: Int, add: String)? {
        guard active else { return nil }
        if let f = coda {
            coda = Hangul.finalPairs.first(where: { $0.value == f })?.key.first
        } else if let v = vowel {
            vowel = Hangul.vowelPairs.first(where: { $0.value == v })?.key.first
            if initial == nil && vowel == nil { return (1, "") }
        } else {
            reset()
            return (1, "")
        }
        return (1, current)
    }
}
