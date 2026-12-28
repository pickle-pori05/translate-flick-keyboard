import Foundation

// アプリの画面と、キーボードのお知らせの文字（TranslateFlick と FlickKeyboard の両方のターゲットに入れる）
// 画面の言語を増やす時は、codes に足して、texts に同じ順番で1つずつ足す。
// 訳は私（AI）が作ったので、出す前に、その言語の人に確認してもらうこと。

enum UIText {
    /// 画面に使える言語
    static let codes = ["en", "ja", "fr", "it", "es", "pt", "zh", "ko", "hi", "ar", "vi"]

    /// 設定画面で選んだ言語。選んでいなければ、iPhoneの言語
    static var current: String {
        let chosen = Settings.screenLanguage
        return codes.contains(chosen) ? chosen : automatic
    }

    /// iPhoneの言語に合うもの。なければ英語
    static var automatic: String {
        for preferred in Locale.preferredLanguages {
            let code = String(preferred.prefix(2))
            if codes.contains(code) { return code }
        }
        return "en"
    }

    /// その言語の、その言語での名前（日本語、Français…）
    static func ownName(_ code: String) -> String {
        let name = Locale(identifier: code).localizedString(forLanguageCode: code) ?? code
        return name.prefix(1).uppercased() + name.dropFirst()
    }

    /// 打つ言語・訳す言語の名前を、画面の言語で（ui が日本語なら「フランス語」）
    static func languageName(_ language: Language, in ui: String) -> String {
        let id = ["ar-lb": "ar_LB", "ar-eg": "ar_EG", "ar-ma": "ar_MA"][language.id] ?? language.id
        guard let name = Locale(identifier: ui).localizedString(forIdentifier: id) else { return language.name }
        return name.prefix(1).uppercased() + name.dropFirst()
    }

    static func rtl(_ ui: String) -> Bool { ui == "ar" }

    /// 画面の文字
    struct Texts {
        let languages, typeIn, translateInto, apply: String
        let key, keyFooter: String
        let tap, tapResult, up, upResult, down, downResult, right, rightResult, upRight, upRightResult, left, leftResult: String
        let polite, casual, undo, listen, pictureLabel: String
        let setup, setupSteps, screenLanguage: String
        let upgradeTitle, upgradeBody, upgradeSoon, close: String
        // キーボードの、1日の上限のお知らせ（limitBody の {time} に、また使える時間が入る）
        let limitTitle, limitBody, limitBuy, later, openApp: String
    }

    static func texts(_ ui: String) -> Texts { all[ui] ?? all["en"]! }

    private static let all: [String: Texts] = [
        "en": Texts(languages: "Languages", typeIn: "I type in", translateInto: "Translate into",
                    apply: "Close and reopen the keyboard to apply. Pick the same language twice to change only the tone.",
                    key: "The translate key",
                    keyFooter: "While you type, the translation appears in the line above the keys. Touch and hold a word in that line to see its meaning and hear it.",
                    tap: "Tap", tapResult: "Translate in a neutral tone", up: "Flick up", upResult: "Polite tone",
                    down: "Flick down", downResult: "Casual tone", right: "Flick right", rightResult: "Listen before you send",
                    upRight: "Up or down, then right", upRightResult: "Listen to that tone", left: "Flick left", leftResult: "Back to what you typed",
                    polite: "Polite", casual: "Casual", undo: "Undo", listen: "Listen",
                    pictureLabel: "The translate key: flick up for polite, down for casual, right to listen, left to undo",
                    setup: "Set up the keyboard",
                    setupSteps: "Settings → General → Keyboard → Keyboards → Add New Keyboard → TranslateFlick. Then tap TranslateFlick and turn on Allow Full Access.",
                    screenLanguage: "Screen language",
                    upgradeTitle: "More translations", upgradeBody: "The free plan has a daily limit. With a paid plan you can translate as much as you like and keep going today.", upgradeSoon: "Coming soon", close: "Close",
                    limitTitle: "You've used today's free translations", limitBody: "You can translate again at {time}. To keep going now, get more translations.", limitBuy: "Get more", later: "Later", openApp: "Open the TranslateFlick app to get more translations"),
        "ja": Texts(languages: "言語", typeIn: "打つ言語", translateInto: "訳す言語",
                    apply: "キーボードを一度閉じて、もう一度開くと変わります。同じ言語を2つ選ぶと、言い方だけを変えます。",
                    key: "翻訳キー",
                    keyFooter: "打っている間、キーの上の行に訳が出ます。その行の単語を長押しすると、意味が出て、読み上げます。",
                    tap: "タップ", tapResult: "ふつうの言い方で訳す", up: "上にフリック", upResult: "丁寧な言い方",
                    down: "下にフリック", downResult: "くだけた言い方", right: "右にフリック", rightResult: "送る前に聞く",
                    upRight: "上か下に動かしてから右", upRightResult: "その言い方で聞く", left: "左にフリック", leftResult: "打った文に戻す",
                    polite: "丁寧", casual: "くだけた", undo: "戻す", listen: "聞く",
                    pictureLabel: "翻訳キー：上で丁寧、下でくだけた言い方、右で聞く、左で戻す",
                    setup: "キーボードの設定",
                    setupSteps: "設定 → 一般 → キーボード → キーボード → 新しいキーボードを追加 → TranslateFlick。そのあと TranslateFlick を押して、「フルアクセスを許可」をオンにします。",
                    screenLanguage: "画面の言語",
                    upgradeTitle: "翻訳の回数を増やす", upgradeBody: "無料では、1日に使える回数に上限があります。有料プランにすると、回数を気にせずに、今日もすぐに続けられます。", upgradeSoon: "準備中です", close: "閉じる",
                    limitTitle: "今日の無料の翻訳を使い切りました", limitBody: "{time}にまた使えます。今すぐ続けるには、回数を増やしてください。", limitBuy: "回数を増やす", later: "あとで", openApp: "TranslateFlick のアプリを開いて、回数を増やしてください"),
        "fr": Texts(languages: "Langues", typeIn: "J'écris en", translateInto: "Traduire en",
                    apply: "Fermez puis rouvrez le clavier pour appliquer. Choisissez deux fois la même langue pour changer seulement le ton.",
                    key: "La touche de traduction",
                    keyFooter: "Pendant que vous écrivez, la traduction s'affiche sur la ligne au-dessus des touches. Touchez longuement un mot de cette ligne pour voir son sens et l'écouter.",
                    tap: "Toucher", tapResult: "Traduire sur un ton neutre", up: "Glisser vers le haut", upResult: "Ton poli",
                    down: "Glisser vers le bas", downResult: "Ton familier", right: "Glisser vers la droite", rightResult: "Écouter avant d'envoyer",
                    upRight: "Haut ou bas, puis droite", upRightResult: "Écouter ce ton", left: "Glisser vers la gauche", leftResult: "Revenir à votre texte",
                    polite: "Poli", casual: "Familier", undo: "Annuler", listen: "Écouter",
                    pictureLabel: "La touche de traduction : haut pour poli, bas pour familier, droite pour écouter, gauche pour annuler",
                    setup: "Installer le clavier",
                    setupSteps: "Réglages → Général → Clavier → Claviers → Ajouter un clavier → TranslateFlick. Touchez ensuite TranslateFlick et activez Autoriser l'accès complet.",
                    screenLanguage: "Langue de l'écran",
                    upgradeTitle: "Plus de traductions", upgradeBody: "L'offre gratuite a une limite par jour. Avec une offre payante, traduisez autant que vous voulez, dès aujourd'hui.", upgradeSoon: "Bientôt disponible", close: "Fermer",
                    limitTitle: "Vous avez utilisé les traductions gratuites du jour", limitBody: "Vous pourrez traduire à nouveau à {time}. Pour continuer maintenant, obtenez plus de traductions.", limitBuy: "En obtenir plus", later: "Plus tard", openApp: "Ouvrez l'app TranslateFlick pour obtenir plus de traductions"),
        "it": Texts(languages: "Lingue", typeIn: "Scrivo in", translateInto: "Traduci in",
                    apply: "Chiudi e riapri la tastiera per applicare. Scegli due volte la stessa lingua per cambiare solo il tono.",
                    key: "Il tasto di traduzione",
                    keyFooter: "Mentre scrivi, la traduzione appare nella riga sopra i tasti. Tieni premuta una parola in quella riga per vederne il significato e ascoltarla.",
                    tap: "Tocca", tapResult: "Traduci con tono neutro", up: "Scorri in alto", upResult: "Tono formale",
                    down: "Scorri in basso", downResult: "Tono informale", right: "Scorri a destra", rightResult: "Ascolta prima di inviare",
                    upRight: "Su o giù, poi a destra", upRightResult: "Ascolta quel tono", left: "Scorri a sinistra", leftResult: "Torna al testo scritto",
                    polite: "Formale", casual: "Informale", undo: "Annulla", listen: "Ascolta",
                    pictureLabel: "Il tasto di traduzione: su per formale, giù per informale, destra per ascoltare, sinistra per annullare",
                    setup: "Configura la tastiera",
                    setupSteps: "Impostazioni → Generali → Tastiera → Tastiere → Aggiungi nuova tastiera → TranslateFlick. Poi tocca TranslateFlick e attiva Consenti accesso completo.",
                    screenLanguage: "Lingua dello schermo",
                    upgradeTitle: "Più traduzioni", upgradeBody: "Il piano gratuito ha un limite giornaliero. Con un piano a pagamento puoi tradurre quanto vuoi, già da oggi.", upgradeSoon: "Prossimamente", close: "Chiudi",
                    limitTitle: "Hai usato le traduzioni gratuite di oggi", limitBody: "Potrai tradurre di nuovo alle {time}. Per continuare ora, ottieni più traduzioni.", limitBuy: "Ottienine di più", later: "Più tardi", openApp: "Apri l'app TranslateFlick per ottenere più traduzioni"),
        "es": Texts(languages: "Idiomas", typeIn: "Escribo en", translateInto: "Traducir al",
                    apply: "Cierra y vuelve a abrir el teclado para aplicar. Elige el mismo idioma dos veces para cambiar solo el tono.",
                    key: "La tecla de traducir",
                    keyFooter: "Mientras escribes, la traducción aparece en la línea encima de las teclas. Mantén pulsada una palabra de esa línea para ver su significado y oírla.",
                    tap: "Tocar", tapResult: "Traducir con tono neutro", up: "Deslizar arriba", upResult: "Tono formal",
                    down: "Deslizar abajo", downResult: "Tono informal", right: "Deslizar a la derecha", rightResult: "Escuchar antes de enviar",
                    upRight: "Arriba o abajo, y luego derecha", upRightResult: "Escuchar ese tono", left: "Deslizar a la izquierda", leftResult: "Volver a lo que escribiste",
                    polite: "Formal", casual: "Informal", undo: "Deshacer", listen: "Escuchar",
                    pictureLabel: "La tecla de traducir: arriba para formal, abajo para informal, derecha para escuchar, izquierda para deshacer",
                    setup: "Configurar el teclado",
                    setupSteps: "Ajustes → General → Teclado → Teclados → Añadir teclado nuevo → TranslateFlick. Después toca TranslateFlick y activa Permitir acceso total.",
                    screenLanguage: "Idioma de la pantalla",
                    upgradeTitle: "Más traducciones", upgradeBody: "El plan gratis tiene un límite diario. Con un plan de pago puedes traducir todo lo que quieras, desde hoy.", upgradeSoon: "Próximamente", close: "Cerrar",
                    limitTitle: "Has usado las traducciones gratis de hoy", limitBody: "Podrás traducir de nuevo a las {time}. Para seguir ahora, consigue más traducciones.", limitBuy: "Conseguir más", later: "Más tarde", openApp: "Abre la app TranslateFlick para conseguir más traducciones"),
        "pt": Texts(languages: "Idiomas", typeIn: "Eu escrevo em", translateInto: "Traduzir para",
                    apply: "Feche e abra o teclado de novo para aplicar. Escolha o mesmo idioma duas vezes para mudar só o tom.",
                    key: "A tecla de traduzir",
                    keyFooter: "Enquanto você digita, a tradução aparece na linha acima das teclas. Toque e segure uma palavra nessa linha para ver o significado e ouvir.",
                    tap: "Tocar", tapResult: "Traduzir em tom neutro", up: "Deslizar para cima", upResult: "Tom formal",
                    down: "Deslizar para baixo", downResult: "Tom informal", right: "Deslizar para a direita", rightResult: "Ouvir antes de enviar",
                    upRight: "Cima ou baixo, depois direita", upRightResult: "Ouvir esse tom", left: "Deslizar para a esquerda", leftResult: "Voltar ao que você digitou",
                    polite: "Formal", casual: "Informal", undo: "Desfazer", listen: "Ouvir",
                    pictureLabel: "A tecla de traduzir: cima para formal, baixo para informal, direita para ouvir, esquerda para desfazer",
                    setup: "Configurar o teclado",
                    setupSteps: "Ajustes → Geral → Teclado → Teclados → Adicionar Novo Teclado → TranslateFlick. Depois toque em TranslateFlick e ative Permitir Acesso Total.",
                    screenLanguage: "Idioma da tela",
                    upgradeTitle: "Mais traduções", upgradeBody: "O plano grátis tem um limite por dia. Com um plano pago, você traduz quanto quiser, já hoje.", upgradeSoon: "Em breve", close: "Fechar",
                    limitTitle: "Você usou as traduções grátis de hoje", limitBody: "Você poderá traduzir de novo às {time}. Para continuar agora, consiga mais traduções.", limitBuy: "Conseguir mais", later: "Depois", openApp: "Abra o app TranslateFlick para conseguir mais traduções"),
        "zh": Texts(languages: "语言", typeIn: "输入语言", translateInto: "翻译成",
                    apply: "关闭键盘再重新打开即可生效。两个都选同一种语言时，只改变语气。",
                    key: "翻译键",
                    keyFooter: "输入时，译文会显示在按键上方的一行。长按这一行里的词，可以看到意思并听到读音。",
                    tap: "轻点", tapResult: "用普通语气翻译", up: "向上滑", upResult: "礼貌语气",
                    down: "向下滑", downResult: "随意语气", right: "向右滑", rightResult: "发送前先听",
                    upRight: "先上或下，再向右", upRightResult: "听这种语气", left: "向左滑", leftResult: "回到你输入的文字",
                    polite: "礼貌", casual: "随意", undo: "撤销", listen: "听",
                    pictureLabel: "翻译键：向上礼貌，向下随意，向右听，向左撤销",
                    setup: "设置键盘",
                    setupSteps: "设置 → 通用 → 键盘 → 键盘 → 添加新键盘 → TranslateFlick。然后轻点 TranslateFlick，打开“允许完全访问”。",
                    screenLanguage: "界面语言",
                    upgradeTitle: "增加翻译次数", upgradeBody: "免费版每天有次数上限。升级到付费版，就能不受限制地翻译，今天就能继续用。", upgradeSoon: "即将推出", close: "关闭",
                    limitTitle: "今天的免费翻译已用完", limitBody: "{time}后可以再次使用。想现在继续，请增加次数。", limitBuy: "增加次数", later: "以后再说", openApp: "请打开 TranslateFlick 应用来增加次数"),
        "ko": Texts(languages: "언어", typeIn: "입력 언어", translateInto: "번역할 언어",
                    apply: "키보드를 닫았다가 다시 열면 적용됩니다. 같은 언어를 두 번 고르면 말투만 바꿉니다.",
                    key: "번역 키",
                    keyFooter: "입력하는 동안 키 위의 줄에 번역이 나타납니다. 그 줄의 단어를 길게 누르면 뜻을 보고 들을 수 있습니다.",
                    tap: "탭", tapResult: "보통 말투로 번역", up: "위로 밀기", upResult: "존댓말",
                    down: "아래로 밀기", downResult: "반말", right: "오른쪽으로 밀기", rightResult: "보내기 전에 듣기",
                    upRight: "위나 아래, 그다음 오른쪽", upRightResult: "그 말투로 듣기", left: "왼쪽으로 밀기", leftResult: "입력한 글로 되돌리기",
                    polite: "존댓말", casual: "반말", undo: "되돌리기", listen: "듣기",
                    pictureLabel: "번역 키: 위는 존댓말, 아래는 반말, 오른쪽은 듣기, 왼쪽은 되돌리기",
                    setup: "키보드 설정",
                    setupSteps: "설정 → 일반 → 키보드 → 키보드 → 새로운 키보드 추가 → TranslateFlick. 그다음 TranslateFlick을 누르고 '전체 접근 허용'을 켜세요.",
                    screenLanguage: "화면 언어",
                    upgradeTitle: "번역 횟수 늘리기", upgradeBody: "무료 플랜은 하루에 쓸 수 있는 횟수가 정해져 있습니다. 유료 플랜이면 횟수 걱정 없이 오늘 바로 계속 쓸 수 있습니다.", upgradeSoon: "준비 중", close: "닫기",
                    limitTitle: "오늘의 무료 번역을 모두 썼습니다", limitBody: "{time}에 다시 쓸 수 있습니다. 지금 계속하려면 횟수를 늘리세요.", limitBuy: "횟수 늘리기", later: "나중에", openApp: "TranslateFlick 앱을 열어 횟수를 늘리세요"),
        "hi": Texts(languages: "भाषाएँ", typeIn: "लिखने की भाषा", translateInto: "अनुवाद की भाषा",
                    apply: "लागू करने के लिए कीबोर्ड बंद करके फिर से खोलें। सिर्फ़ लहजा बदलने के लिए दोनों में एक ही भाषा चुनें।",
                    key: "अनुवाद की कुंजी",
                    keyFooter: "लिखते समय, अनुवाद कुंजियों के ऊपर वाली पंक्ति में दिखता है। उस पंक्ति के किसी शब्द को दबाकर रखें, तो उसका अर्थ दिखेगा और सुनाई देगा।",
                    tap: "टैप", tapResult: "सामान्य लहजे में अनुवाद", up: "ऊपर स्वाइप", upResult: "विनम्र लहजा",
                    down: "नीचे स्वाइप", downResult: "अनौपचारिक लहजा", right: "दाईं ओर स्वाइप", rightResult: "भेजने से पहले सुनें",
                    upRight: "ऊपर या नीचे, फिर दाईं ओर", upRightResult: "उस लहजे में सुनें", left: "बाईं ओर स्वाइप", leftResult: "अपने लिखे पर वापस",
                    polite: "विनम्र", casual: "अनौपचारिक", undo: "वापस", listen: "सुनें",
                    pictureLabel: "अनुवाद की कुंजी: ऊपर विनम्र, नीचे अनौपचारिक, दाईं ओर सुनें, बाईं ओर वापस",
                    setup: "कीबोर्ड सेट करें",
                    setupSteps: "सेटिंग्ज़ → सामान्य → कीबोर्ड → कीबोर्ड → नया कीबोर्ड जोड़ें → TranslateFlick। फिर TranslateFlick पर टैप करें और \"पूरी पहुँच दें\" चालू करें।",
                    screenLanguage: "स्क्रीन की भाषा",
                    upgradeTitle: "ज़्यादा अनुवाद", upgradeBody: "मुफ़्त प्लान में रोज़ की एक सीमा है। पेड प्लान से आप जितना चाहें अनुवाद कर सकते हैं, आज से ही।", upgradeSoon: "जल्द आ रहा है", close: "बंद करें",
                    limitTitle: "आज के मुफ़्त अनुवाद खत्म हो गए", limitBody: "आप {time} पर फिर से अनुवाद कर सकेंगे। अभी जारी रखने के लिए और अनुवाद लें।", limitBuy: "और लें", later: "बाद में", openApp: "और अनुवाद के लिए TranslateFlick ऐप खोलें"),
        "ar": Texts(languages: "اللغات", typeIn: "أكتب بـ", translateInto: "الترجمة إلى",
                    apply: "أغلق لوحة المفاتيح وافتحها من جديد للتطبيق. اختر اللغة نفسها مرتين لتغيير الأسلوب فقط.",
                    key: "زر الترجمة",
                    keyFooter: "أثناء الكتابة تظهر الترجمة في السطر فوق المفاتيح. المس كلمة في ذلك السطر مطولًا لترى معناها وتسمعها.",
                    tap: "لمسة", tapResult: "ترجمة بأسلوب عادي", up: "اسحب لأعلى", upResult: "أسلوب مهذب",
                    down: "اسحب لأسفل", downResult: "أسلوب عفوي", right: "اسحب لليمين", rightResult: "استمع قبل الإرسال",
                    upRight: "لأعلى أو لأسفل ثم لليمين", upRightResult: "استمع بهذا الأسلوب", left: "اسحب لليسار", leftResult: "العودة إلى ما كتبته",
                    polite: "مهذب", casual: "عفوي", undo: "تراجع", listen: "استمع",
                    pictureLabel: "زر الترجمة: لأعلى للأسلوب المهذب، لأسفل للعفوي، لليمين للاستماع، لليسار للتراجع",
                    setup: "إعداد لوحة المفاتيح",
                    setupSteps: "الإعدادات ← عام ← لوحة المفاتيح ← لوحات المفاتيح ← إضافة لوحة مفاتيح جديدة ← TranslateFlick. ثم المس TranslateFlick وفعّل السماح بالوصول الكامل.",
                    screenLanguage: "لغة الشاشة",
                    upgradeTitle: "ترجمات أكثر", upgradeBody: "للخطة المجانية حد يومي. مع خطة مدفوعة يمكنك الترجمة كما تشاء، ابتداءً من اليوم.", upgradeSoon: "قريبًا", close: "إغلاق",
                    limitTitle: "استخدمت ترجمات اليوم المجانية", limitBody: "يمكنك الترجمة مرة أخرى الساعة {time}. للمتابعة الآن، احصل على ترجمات أكثر.", limitBuy: "احصل على المزيد", later: "لاحقًا", openApp: "افتح تطبيق TranslateFlick للحصول على ترجمات أكثر"),
        "vi": Texts(languages: "Ngôn ngữ", typeIn: "Tôi gõ bằng", translateInto: "Dịch sang",
                    apply: "Đóng rồi mở lại bàn phím để áp dụng. Chọn cùng một ngôn ngữ hai lần để chỉ đổi cách nói.",
                    key: "Phím dịch",
                    keyFooter: "Khi bạn gõ, bản dịch hiện ở dòng phía trên các phím. Chạm và giữ một từ ở dòng đó để xem nghĩa và nghe.",
                    tap: "Chạm", tapResult: "Dịch với giọng bình thường", up: "Vuốt lên", upResult: "Giọng lịch sự",
                    down: "Vuốt xuống", downResult: "Giọng thân mật", right: "Vuốt sang phải", rightResult: "Nghe trước khi gửi",
                    upRight: "Lên hoặc xuống, rồi sang phải", upRightResult: "Nghe giọng đó", left: "Vuốt sang trái", leftResult: "Trở lại câu bạn đã gõ",
                    polite: "Lịch sự", casual: "Thân mật", undo: "Hoàn tác", listen: "Nghe",
                    pictureLabel: "Phím dịch: lên là lịch sự, xuống là thân mật, phải để nghe, trái để hoàn tác",
                    setup: "Cài đặt bàn phím",
                    setupSteps: "Cài đặt → Cài đặt chung → Bàn phím → Bàn phím → Thêm bàn phím mới → TranslateFlick. Sau đó chạm vào TranslateFlick và bật Cho phép Truy cập đầy đủ.",
                    screenLanguage: "Ngôn ngữ màn hình",
                    upgradeTitle: "Thêm lượt dịch", upgradeBody: "Gói miễn phí có giới hạn mỗi ngày. Với gói trả phí, bạn dịch bao nhiêu cũng được, ngay hôm nay.", upgradeSoon: "Sắp ra mắt", close: "Đóng",
                    limitTitle: "Bạn đã dùng hết lượt dịch miễn phí hôm nay", limitBody: "Bạn có thể dịch lại lúc {time}. Để tiếp tục ngay, hãy thêm lượt dịch.", limitBuy: "Thêm lượt", later: "Để sau", openApp: "Mở ứng dụng TranslateFlick để thêm lượt dịch"),
    ]
}

// MARK: - Keyboard text

/// Words shown inside the keyboard (notes, button names for VoiceOver).
/// Every language has the same list, in the order of `Key`.
/// `{code}`, `{n}` and `{native}` are replaced in code.
extension UIText {
    enum Key: Int, CaseIterable {
        case fullAccess, nothingToTranslate, textChanged, noConnection, nothingToUndo, nothingToSpeak, waitTranslation
        case meaningFailed, loadingDictionary, noDictionary, noEmoji
        case limitMinute, busy, badKey, noModel, otherError
        case translateOn, translateOff, offNote
        case shift, delete, emoji, nextKeyboard, backToKeys, recentEmoji, emojiGroup, nowNative, nowLatin
    }

    /// The keyboard text in the language chosen on the settings screen
    static func key(_ k: Key) -> String {
        let list = keyboard[current] ?? keyboard["en"]!
        return k.rawValue < list.count ? list[k.rawValue] : keyboard["en"]![k.rawValue]
    }

    private static let keyboard: [String: [String]] = [
        "en": ["Turn on Allow Full Access in Settings", "Nothing to translate", "The text changed, so I stopped. Tap again",
               "Couldn't translate. Check your connection and tap again", "Nothing to undo", "Nothing to read aloud",
               "Wait a moment for the translation",
               "Couldn't find the meaning", "Loading the dictionary…", "The dictionary is missing", "The emoji file is missing",
               "Translation limit reached. Wait about a minute and tap again", "Google is busy. Wait a moment and tap again",
               "The API key doesn't work ({code}). Check the key", "Translation model not found (404)",
               "Couldn't translate (Gemini error {code})",
               "Translation on", "Translation off", "Translation is off. Tap the button on the right to turn it on",
               "Shift", "Delete", "Emoji", "Next keyboard", "Back to the keyboard", "Recently used", "Group {n}",
               "Now {native}. Tap for English letters", "Now English letters. Tap for {native}"],
        "ja": ["設定で「フルアクセスを許可」をオンにしてください", "訳す文がありません", "文が変わったので止めました。もう一度押してください",
               "翻訳できませんでした。通信を確認して、もう一度押してください", "戻せる文がありません", "読み上げる文がありません",
               "訳ができるまで、少し待ってください",
               "意味を調べられませんでした", "辞書を読み込み中…", "辞書がありません", "絵文字のファイルがありません",
               "翻訳の回数の上限です。1分ほど待ってから、もう一度押してください", "Googleが混んでいます。少し待って、もう一度押してください",
               "APIキーが使えません（{code}）。キーを確認してください", "翻訳のモデルが見つかりません（404）",
               "翻訳できませんでした（Geminiのエラー {code}）",
               "翻訳オン", "翻訳オフ", "翻訳はオフです。右のボタンでオンにできます",
               "大文字", "削除", "絵文字", "次のキーボード", "キーボードに戻る", "最近使った絵文字", "グループ{n}",
               "いまは{native}。押すと英字", "いまは英字。押すと{native}"],
        "fr": ["Activez Autoriser l'accès complet dans Réglages", "Rien à traduire", "Le texte a changé, j'ai arrêté. Touchez à nouveau",
               "Traduction impossible. Vérifiez la connexion et touchez à nouveau", "Rien à annuler", "Rien à lire",
               "Attendez un instant la traduction",
               "Impossible de trouver le sens", "Chargement du dictionnaire…", "Le dictionnaire manque", "Le fichier des emoji manque",
               "Limite de traductions atteinte. Attendez environ une minute", "Google est occupé. Attendez un peu et touchez à nouveau",
               "La clé API ne marche pas ({code}). Vérifiez la clé", "Modèle de traduction introuvable (404)",
               "Traduction impossible (erreur Gemini {code})",
               "Traduction activée", "Traduction désactivée", "La traduction est désactivée. Touchez le bouton à droite pour l'activer",
               "Majuscule", "Supprimer", "Emoji", "Clavier suivant", "Retour au clavier", "Utilisés récemment", "Groupe {n}",
               "{native} activé. Touchez pour les lettres latines", "Lettres latines. Touchez pour {native}"],
        "it": ["Attiva Consenti accesso completo in Impostazioni", "Niente da tradurre", "Il testo è cambiato, mi sono fermato. Tocca di nuovo",
               "Impossibile tradurre. Controlla la connessione e tocca di nuovo", "Niente da annullare", "Niente da leggere",
               "Aspetta un attimo la traduzione",
               "Impossibile trovare il significato", "Caricamento del dizionario…", "Manca il dizionario", "Manca il file delle emoji",
               "Limite di traduzioni raggiunto. Aspetta circa un minuto", "Google è occupato. Aspetta un po' e tocca di nuovo",
               "La chiave API non funziona ({code}). Controlla la chiave", "Modello di traduzione non trovato (404)",
               "Impossibile tradurre (errore Gemini {code})",
               "Traduzione attiva", "Traduzione disattivata", "La traduzione è disattivata. Tocca il pulsante a destra per attivarla",
               "Maiuscole", "Elimina", "Emoji", "Tastiera successiva", "Torna alla tastiera", "Usate di recente", "Gruppo {n}",
               "Ora {native}. Tocca per le lettere latine", "Ora lettere latine. Tocca per {native}"],
        "es": ["Activa Permitir acceso total en Ajustes", "No hay nada que traducir", "El texto cambió y me detuve. Toca otra vez",
               "No se pudo traducir. Revisa la conexión y toca otra vez", "No hay nada que deshacer", "No hay nada que leer",
               "Espera un momento la traducción",
               "No se encontró el significado", "Cargando el diccionario…", "Falta el diccionario", "Falta el archivo de emojis",
               "Límite de traducciones alcanzado. Espera un minuto", "Google está ocupado. Espera un poco y toca otra vez",
               "La clave API no funciona ({code}). Revisa la clave", "No se encontró el modelo de traducción (404)",
               "No se pudo traducir (error de Gemini {code})",
               "Traducción activada", "Traducción desactivada", "La traducción está desactivada. Toca el botón de la derecha para activarla",
               "Mayúsculas", "Borrar", "Emoji", "Siguiente teclado", "Volver al teclado", "Usados recientemente", "Grupo {n}",
               "Ahora {native}. Toca para letras latinas", "Ahora letras latinas. Toca para {native}"],
        "pt": ["Ative Permitir Acesso Total nos Ajustes", "Nada para traduzir", "O texto mudou, então parei. Toque de novo",
               "Não deu para traduzir. Verifique a conexão e toque de novo", "Nada para desfazer", "Nada para ler",
               "Espere um pouco pela tradução",
               "Não deu para achar o significado", "Carregando o dicionário…", "Falta o dicionário", "Falta o arquivo de emojis",
               "Limite de traduções atingido. Espere cerca de um minuto", "O Google está ocupado. Espere um pouco e toque de novo",
               "A chave da API não funciona ({code}). Verifique a chave", "Modelo de tradução não encontrado (404)",
               "Não deu para traduzir (erro do Gemini {code})",
               "Tradução ligada", "Tradução desligada", "A tradução está desligada. Toque no botão à direita para ligar",
               "Maiúsculas", "Apagar", "Emoji", "Próximo teclado", "Voltar ao teclado", "Usados recentemente", "Grupo {n}",
               "Agora {native}. Toque para letras latinas", "Agora letras latinas. Toque para {native}"],
        "zh": ["请在设置中打开“允许完全访问”", "没有要翻译的文字", "文字变了，已停止。请再点一次",
               "无法翻译。请检查网络后再点一次", "没有可以撤销的文字", "没有可以朗读的文字",
               "请稍等，译文马上就好",
               "查不到意思", "正在加载词库…", "缺少词库", "缺少表情文件",
               "已达到翻译次数上限。请等一分钟左右再点", "Google 正忙。请稍等后再点一次",
               "API 密钥无法使用（{code}）。请检查密钥", "找不到翻译模型（404）",
               "无法翻译（Gemini 错误 {code}）",
               "翻译已开", "翻译已关", "翻译已关闭。点右边的按钮可以打开",
               "大写", "删除", "表情", "下一个键盘", "返回键盘", "最近使用", "第{n}组",
               "现在是{native}。点一下切换到英文字母", "现在是英文字母。点一下切换到{native}"],
        "ko": ["설정에서 '전체 접근 허용'을 켜 주세요", "번역할 글이 없습니다", "글이 바뀌어서 멈췄습니다. 다시 눌러 주세요",
               "번역하지 못했습니다. 연결을 확인하고 다시 눌러 주세요", "되돌릴 글이 없습니다", "읽어 줄 글이 없습니다",
               "번역이 될 때까지 잠시 기다려 주세요",
               "뜻을 찾지 못했습니다", "사전을 불러오는 중…", "사전이 없습니다", "이모지 파일이 없습니다",
               "번역 횟수 한도입니다. 1분쯤 기다렸다가 다시 눌러 주세요", "Google이 혼잡합니다. 잠시 후 다시 눌러 주세요",
               "API 키를 쓸 수 없습니다 ({code}). 키를 확인해 주세요", "번역 모델을 찾을 수 없습니다 (404)",
               "번역하지 못했습니다 (Gemini 오류 {code})",
               "번역 켬", "번역 끔", "번역이 꺼져 있습니다. 오른쪽 버튼으로 켤 수 있습니다",
               "대문자", "삭제", "이모지", "다음 키보드", "키보드로 돌아가기", "최근 사용", "그룹 {n}",
               "지금은 {native}. 누르면 영문", "지금은 영문. 누르면 {native}"],
        "hi": ["सेटिंग्ज़ में \"पूरी पहुँच दें\" चालू करें", "अनुवाद के लिए कुछ नहीं है", "लिखा हुआ बदल गया, इसलिए रोक दिया। फिर से दबाएँ",
               "अनुवाद नहीं हो सका। कनेक्शन देखें और फिर से दबाएँ", "वापस करने के लिए कुछ नहीं है", "पढ़ने के लिए कुछ नहीं है",
               "अनुवाद के लिए थोड़ा रुकें",
               "अर्थ नहीं मिला", "शब्दकोश लोड हो रहा है…", "शब्दकोश नहीं है", "इमोजी फ़ाइल नहीं है",
               "अनुवाद की सीमा पूरी हो गई। लगभग एक मिनट रुकें", "Google व्यस्त है। थोड़ा रुककर फिर से दबाएँ",
               "API कुंजी काम नहीं कर रही ({code})। कुंजी जाँचें", "अनुवाद मॉडल नहीं मिला (404)",
               "अनुवाद नहीं हो सका (Gemini त्रुटि {code})",
               "अनुवाद चालू", "अनुवाद बंद", "अनुवाद बंद है। चालू करने के लिए दाईं ओर का बटन दबाएँ",
               "बड़े अक्षर", "मिटाएँ", "इमोजी", "अगला कीबोर्ड", "कीबोर्ड पर वापस", "हाल में इस्तेमाल", "समूह {n}",
               "अभी {native}। अंग्रेज़ी अक्षरों के लिए दबाएँ", "अभी अंग्रेज़ी अक्षर। {native} के लिए दबाएँ"],
        "ar": ["فعّل السماح بالوصول الكامل في الإعدادات", "لا يوجد نص للترجمة", "تغيّر النص فتوقفت. المس مرة أخرى",
               "تعذّرت الترجمة. تحقق من الاتصال والمس مرة أخرى", "لا يوجد ما يمكن التراجع عنه", "لا يوجد نص للقراءة",
               "انتظر لحظة حتى تجهز الترجمة",
               "تعذّر إيجاد المعنى", "جارٍ تحميل القاموس…", "القاموس غير موجود", "ملف الرموز التعبيرية غير موجود",
               "وصلت إلى حد الترجمات. انتظر دقيقة تقريبًا", "Google مشغول. انتظر قليلًا والمس مرة أخرى",
               "مفتاح API لا يعمل ({code}). تحقق من المفتاح", "نموذج الترجمة غير موجود (404)",
               "تعذّرت الترجمة (خطأ Gemini {code})",
               "الترجمة مفعّلة", "الترجمة متوقفة", "الترجمة متوقفة. المس الزر على اليمين لتفعيلها",
               "حروف كبيرة", "حذف", "رموز تعبيرية", "لوحة المفاتيح التالية", "العودة إلى لوحة المفاتيح", "المستخدمة مؤخرًا", "المجموعة {n}",
               "الآن {native}. المس للحروف اللاتينية", "الآن حروف لاتينية. المس لـ {native}"],
        "vi": ["Hãy bật Cho phép Truy cập đầy đủ trong Cài đặt", "Không có gì để dịch", "Câu đã thay đổi nên đã dừng. Hãy chạm lại",
               "Không dịch được. Kiểm tra kết nối rồi chạm lại", "Không có gì để hoàn tác", "Không có gì để đọc",
               "Chờ một chút để có bản dịch",
               "Không tìm được nghĩa", "Đang tải từ điển…", "Thiếu từ điển", "Thiếu tệp emoji",
               "Đã hết lượt dịch. Chờ khoảng một phút rồi chạm lại", "Google đang bận. Chờ một chút rồi chạm lại",
               "Khóa API không dùng được ({code}). Hãy kiểm tra khóa", "Không tìm thấy mô hình dịch (404)",
               "Không dịch được (lỗi Gemini {code})",
               "Đã bật dịch", "Đã tắt dịch", "Dịch đang tắt. Chạm nút bên phải để bật",
               "Chữ hoa", "Xóa", "Emoji", "Bàn phím tiếp theo", "Trở lại bàn phím", "Dùng gần đây", "Nhóm {n}",
               "Đang là {native}. Chạm để dùng chữ Latin", "Đang là chữ Latin. Chạm để dùng {native}"],
    ]
}
