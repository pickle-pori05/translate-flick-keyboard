import Foundation

// 言語と設定。アプリ（TranslateFlick）とキーボード（FlickKeyboard）の両方で使う。
// Xcode の Target Membership で、TranslateFlick と FlickKeyboard の両方にチェックを入れる。
//
// 言語を増やす時は、下の all に1つ足して、inputs（打つ言語）か outputs（訳す先）に名前を入れるだけでよい。

/// 打つ時に使うキーボード
enum KeyboardKind {
    case flick    // 日本語のフリック（英語キーボードにも切り替えられる）
    case latin    // 英語の並びのキーボード
    case hangul   // 韓国語（英語の並びの位置に、ハングルの字母）
    case pinyin   // 中国語（ピンインを打って、漢字の候補から選ぶ。iPhoneのピンイン入力と同じ）
}

struct Language: Identifiable, Hashable {
    let id: String           // 言語の記号（"en"、"fr" など）
    let name: String         // 設定画面に出す名前（英語）
    let english: String      // AI への頼み方に使う名前
    let writeAs: String      // 訳す先の時、どう書くか（"Hindi in Devanagari script" など）
    let typedAs: String      // 打つ言語の時、どう打たれているか（AI への説明）
    let keyboard: KeyboardKind
    let voice: String        // 読み上げの声
    let spaced: Bool         // 単語の間に空白を入れる言語か（中国語・日本語は false）
    let normal: String       // 押した時の言い方（AI への説明）
    let polite: String       // 上に弾いた時の言い方
    let casual: String       // 下に弾いた時の言い方
    let politeLabel: String  // 上に弾いた時、キーに出す名前
    let casualLabel: String  // 下に弾いた時、キーに出す名前
    var rtl = false          // 右から左に書く言語か（アラビア語）。最後に置く（書かなければ false）
}

enum Languages {
    static let english = Language(
        id: "en", name: "English", english: "English", writeAs: "English", typedAs: "", keyboard: .latin,
        voice: "en-US", spaced: true,
        normal: "neutral", polite: "polite, as to a professor or a client", casual: "casual, as when texting a close friend",
        politeLabel: "Polite", casualLabel: "Casual")

    static let japanese = Language(
        id: "ja", name: "Japanese", english: "Japanese", writeAs: "Japanese",
        typedAs: "It is often typed in hiragana only without kanji, so work out the words from context.",
        keyboard: .flick, voice: "ja-JP", spaced: false,
        normal: "neutral polite Japanese with です and ます",
        polite: "everyday business Japanese, as in an email or chat to a colleague in another team or to a client you work with often: です and ます with a few common keigo such as いただけますか, いたします and ございます, not stiff or overly formal (avoid 恐悦至極, 賜りますよう, 何卒 and long chains of keigo)",
        casual: "casual Japanese without です and ます, as to a close friend",
        politeLabel: "敬語", casualLabel: "タメ口")

    static let all: [Language] = [
        english,
        japanese,
        Language(id: "fr", name: "French", english: "French", writeAs: "French", typedAs: "It may be typed without accents.",
                 keyboard: .latin, voice: "fr-FR", spaced: true,
                 normal: "neutral", polite: "formal, using vous", casual: "informal, using tu",
                 politeLabel: "vous", casualLabel: "tu"),
        Language(id: "it", name: "Italian", english: "Italian", writeAs: "Italian", typedAs: "It may be typed without accents.",
                 keyboard: .latin, voice: "it-IT", spaced: true,
                 normal: "neutral", polite: "formal, using Lei", casual: "informal, using tu",
                 politeLabel: "Lei", casualLabel: "tu"),
        Language(id: "es", name: "Spanish", english: "Spanish", writeAs: "Spanish", typedAs: "It may be typed without accents.",
                 keyboard: .latin, voice: "es-ES", spaced: true,
                 normal: "neutral", polite: "formal, using usted", casual: "informal, using tú",
                 politeLabel: "usted", casualLabel: "tú"),
        Language(id: "pt", name: "Portuguese", english: "Portuguese", writeAs: "Brazilian Portuguese", typedAs: "It may be typed without accents.",
                 keyboard: .latin, voice: "pt-BR", spaced: true,
                 normal: "neutral, using você", polite: "formal, using o senhor or a senhora", casual: "casual and friendly, using você",
                 politeLabel: "o senhor", casualLabel: "você"),
        Language(id: "zh", name: "Chinese", english: "Chinese", writeAs: "Simplified Chinese",
                 typedAs: "It is in Chinese characters, maybe with some pinyin without tone marks, so work out the words from context.",
                 keyboard: .pinyin, voice: "zh-CN", spaced: false,
                 normal: "neutral", polite: "polite, using 您", casual: "casual, using 你",
                 politeLabel: "您", casualLabel: "你"),
        Language(id: "ko", name: "Korean", english: "Korean", writeAs: "Korean", typedAs: "",
                 keyboard: .hangul, voice: "ko-KR", spaced: true,
                 normal: "neutral polite speech (해요체)", polite: "formal honorific speech (합쇼체)", casual: "casual speech (반말)",
                 politeLabel: "존댓말", casualLabel: "반말"),
        Language(id: "hi", name: "Hindi", english: "Hindi", writeAs: "Hindi in Devanagari script",
                 typedAs: "It is often typed in Latin letters (Hinglish), so work out the words from context.",
                 keyboard: .latin, voice: "hi-IN", spaced: true,
                 normal: "neutral", polite: "respectful, using आप", casual: "informal, using तुम",
                 politeLabel: "आप", casualLabel: "तुम"),
        Language(id: "ar-lb", name: "Arabic (Lebanon)", english: "Lebanese Arabic", writeAs: "Lebanese Arabic in Arabic script",
                 typedAs: "It is often typed in Arabizi (Latin letters, with numbers such as 3 for ع and 7 for ح), so work out the words from context.", keyboard: .latin, voice: "ar", spaced: true,
                 normal: "neutral", polite: "polite and respectful, as to an older person or a client", casual: "casual, as to a close friend",
                 politeLabel: "Polite", casualLabel: "Casual", rtl: true),
        Language(id: "ar-eg", name: "Arabic (Egypt)", english: "Egyptian Arabic", writeAs: "Egyptian Arabic in Arabic script",
                 typedAs: "It is often typed in Arabizi (Latin letters, with numbers such as 3 for ع and 7 for ح), so work out the words from context.", keyboard: .latin, voice: "ar", spaced: true,
                 normal: "neutral", polite: "polite and respectful, using حضرتك", casual: "casual, using انت",
                 politeLabel: "حضرتك", casualLabel: "انت", rtl: true),
        Language(id: "ar-ma", name: "Arabic (Morocco)", english: "Moroccan Arabic (Darija)", writeAs: "Moroccan Darija in Arabic script",
                 typedAs: "It is often typed in Arabizi (Latin letters, with numbers such as 3 for ع and 7 for ح), so work out the words from context.", keyboard: .latin, voice: "ar", spaced: true,
                 normal: "neutral", polite: "polite and respectful, as to an older person or a client", casual: "casual, as to a close friend",
                 politeLabel: "Polite", casualLabel: "Casual", rtl: true),
        Language(id: "vi", name: "Vietnamese", english: "Vietnamese", writeAs: "Vietnamese with full tone marks",
                 typedAs: "It may be typed without tone marks, so work out the words from context.",
                 keyboard: .latin, voice: "vi-VN", spaced: true,
                 normal: "neutral and polite", polite: "very polite, using anh or chị and ending with ạ", casual: "casual, using bạn and mình, as to a close friend",
                 politeLabel: "ạ", casualLabel: "bạn", rtl: false),
    ]

    /// 打つ言語と、訳す先の言語。今はどちらも全部
    static let inputs: [Language] = all
    static let outputs: [Language] = all

    /// 空白キーと改行キーの名前。その言語の iPhone のキーボードに近い書き方にする
    static let keyNames: [String: (space: String, ret: String)] = [
        "ja": ("空白", "改行"),
        "en": ("space", "return"),
        "fr": ("espace", "retour"),
        "it": ("spazio", "invio"),
        "es": ("espacio", "intro"),
        "pt": ("espaço", "retorno"),
        "zh": ("空格", "换行"),
        "ko": ("스페이스", "엔터"),
        "hi": ("स्पेस", "रिटर्न"),
        "ar-lb": ("مسافة", "إدخال"),
        "ar-eg": ("مسافة", "إدخال"),
        "ar-ma": ("مسافة", "إدخال"),
        "vi": ("dấu cách", "xuống dòng"),
    ]

    static func find(_ id: String, default fallback: Language) -> Language {
        all.first { $0.id == id } ?? fallback
    }
}

/// アプリとキーボードで共有する設定（App Groups の共有の物置に保存する）
enum Settings {
    static let group = "group.com.picklepori.translateflick"
    static var store: UserDefaults { UserDefaults(suiteName: group) ?? .standard }

    /// 設定画面で選んだ、画面の言語（キーボードのお知らせも同じ言語にする）。空なら、iPhoneの言語
    static var screenLanguage: String { store.string(forKey: "screenLanguage") ?? "" }

    static var inputID: String {
        get { store.string(forKey: "input") ?? Languages.japanese.id }
        set { store.set(newValue, forKey: "input") }
    }

    static var outputID: String {
        get { store.string(forKey: "output") ?? Languages.english.id }
        set { store.set(newValue, forKey: "output") }
    }

    /// 翻訳モードのオン・オフ（キーボードの右上のボタン）。オフの時は、ふつうのキーボードとして使い、Geminiに送らない
    static var translateOn: Bool {
        get { store.object(forKey: "translateOn") as? Bool ?? true }
        set { store.set(newValue, forKey: "translateOn") }
    }

    static var input: Language { Languages.find(inputID, default: Languages.japanese) }
    static var output: Language { Languages.find(outputID, default: Languages.english) }
}
