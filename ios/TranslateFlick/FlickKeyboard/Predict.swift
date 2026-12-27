//  Predict.swift  （FlickKeyboard に入れる）
//
//  次の単語の予測（iPhoneの予測と同じく、単語を打ち終えた後に3つ出す）。
//  next_en.txt、next_fr.txt、next_it.txt、next_es.txt を FlickKeyboard に入れる。
//  1行が「単語<TAB>次の単語;次の単語;次の単語」。
//  元は Google Books Ngram のよく使う2語（orgtre/google-books-ngram-frequency、CC BY 3.0）。
//  ポルトガル語は、まだ一覧がないので、よく使う言葉だけ出す。

import Foundation

enum Predict {
    private static var tables: [String: [String: [String]]] = [:]

    /// 文の始めに出す言葉
    static func starters(_ language: String) -> [String] {
        ["en": ["I", "The", "I'm"], "fr": ["Je", "C'est", "Merci"], "it": ["Ciao", "Io", "Grazie"],
         "es": ["Hola", "Yo", "Gracias"], "pt": ["Oi", "Eu", "Obrigado"]][language] ?? []
    }

    /// word の次によく来る言葉。わからない時は、よく使う言葉
    static func next(after word: String, language: String) -> [String] {
        if let found = table(language)[word], !found.isEmpty { return found }
        return ["en": ["the", "to", "and"], "fr": ["de", "la", "et"], "it": ["di", "e", "il"],
                "es": ["de", "la", "que"], "pt": ["de", "que", "e"]][language] ?? []
    }

    private static func table(_ language: String) -> [String: [String]] {
        if let t = tables[language] { return t }
        var t: [String: [String]] = [:]
        if let url = Bundle.main.url(forResource: "next_" + language, withExtension: "txt"),
           let text = try? String(contentsOf: url, encoding: .utf8) {
            for line in text.split(separator: "\n") {
                let parts = line.split(separator: "\t")
                if parts.count == 2 { t[String(parts[0])] = parts[1].split(separator: ";").map(String.init) }
            }
        }
        tables[language] = t
        return t
    }
}
