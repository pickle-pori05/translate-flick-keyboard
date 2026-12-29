# TranslateFlick

An iPhone keyboard that translates while you type. You write in your own language, see the translation live in a line above the keys, and flick one key to send it in the tone you want.

The goal is to **learn a language naturally by using it**, not through lessons.

> **Keep this repository private.** Never commit `Secrets.swift` (it holds the Gemini API key). See [API key](#api-key).

## Class project: CSC 7020 (LLMs)

TranslateFlick is our team project for CSC 7020, **Track 2: AI Engineering**. The goal is to turn the keyboard into an **AI agent** that uses context (who writes, who reads, formal or casual) to fix translation errors. The first focus is **Japanese → Portuguese**, where gender and missing subjects often cause mistakes.

**Team:** Misato, Yasmin, Gonzalo

**Planning sheet:** [TranslateFlick – CSC 7020 Planning (Google Sheet)](https://docs.google.com/spreadsheets/d/1-XsdsX8iMtKoTpUXaHDwKOh9OFQ6a6GqzRqQad3eqrQ/edit?gid=1598107243#gid=1598107243)
- **Issues & ideas** tab: add agent issues, bugs and ideas, one per row. Choose the type (Agent issue, Bug or Idea) and write a real example when you can, e.g. "ありがとう" → "Obrigado" → should be "Obrigada".
- **Tasks** tab: tasks, owners, due dates and status. We fill it in after we choose the agent features.

**Deadline:** to confirm

### Plan

1. Read this repo and try the app
2. Choose the AI agent features (short call)
3. Split the tasks
4. Build → test → evaluate
5. Report, slides and live demo

### What we must hand in (from the project description)

- **Code repository:** the app, prompts and agent workflow, testing and evaluation scripts, evaluation results, `requirements.txt`, example inputs and outputs, and this README.
- **Report (5–10 pages):** problem and users, requirements, architecture, models and technologies, testing and evaluation, comparison with simpler baselines, limitations, conclusion.
- **15-minute presentation with a live demo.**

The description also says that only connecting an interface to an LLM API is not enough. We need real agent features (for example memory, reasoning and checking) and a comparison against simpler baselines.

## Features

### The translate key

| Gesture | Result |
|---|---|
| Tap | Translate in a neutral tone |
| Flick up | Polite tone |
| Flick down | Casual tone |
| Flick right | Listen before you send |
| Up or down, then right | Listen to that tone |
| Flick left | Back to what you typed (flick again to redo) |

### While typing

- **Live translation:** after you stop typing for about 0.6 s, the translation appears in the line above the keys.
- **Word meaning:** touch and hold a word in that line to see its meaning (in your own language) and hear it. Idioms are shown as one blue phrase.
- **One sentence at a time:** translated sentences stay in the text field, and only the next part is translated.
- **Mixed input:** for example, "I want to よやく a table" turns the Japanese part into English.
- **Translation on/off:** the small button at the top right of the keyboard turns translation off. When it is off, the keyboard works as a normal keyboard and sends nothing to Gemini.

### Languages

Any input language can be translated into any output language. If you pick the same language twice, only the tone changes (for example, casual Japanese → business Japanese).

| Language | Keyboard | Suggestions |
|---|---|---|
| Japanese | Flick, or QWERTY with romaji (A/あ) | Kana–kanji conversion (on the device) |
| English, French, Italian, Spanish, Portuguese (Brazil) | QWERTY, long-press for accents (é, ě…) | 3 word suggestions + next-word prediction (not yet for Portuguese) |
| Chinese (Simplified) | QWERTY with pinyin (A/中) | Pinyin → Chinese characters, like the iPhone pinyin keyboard |
| Korean | Dubeolsik hangul (A/한) | — |
| Hindi | QWERTY (Hinglish) | — |
| Arabic (Lebanon, Egypt, Morocco) | QWERTY (Arabizi) | — |
| Vietnamese | QWERTY | — |

The space and return keys use each language's usual labels.

### The settings app

- Choose **"I type in"** and **"Translate into"**.
- A picture and a list explain the translate key.
- 🌐 at the top right changes the screen language (11 languages). Keyboard messages use the same language.
- When the free daily limit is reached, the keyboard shows a popup. "Get more" opens the app's upgrade screen. Payment is not built yet.

## Folder structure

```
ios/TranslateFlick/
├── TranslateFlick.xcodeproj
├── TranslateFlick/            # the app (settings screen)
│   ├── TranslateFlickApp.swift
│   ├── ContentView.swift      # settings, translate-key help, upgrade screen
│   └── UIText.swift           # all screen and keyboard text (11 languages) — also in FlickKeyboard
└── FlickKeyboard/             # the keyboard extension
    ├── KeyboardViewController.swift   # keys, gestures, translation, speech, popups
    ├── Languages.swift        # languages and shared settings — also in TranslateFlick
    ├── Converter.swift        # Japanese kana–kanji conversion
    ├── Hangul.swift           # Korean hangul composition
    ├── Pinyin.swift           # Chinese pinyin → characters
    ├── Predict.swift          # next-word prediction
    ├── Secrets.swift.example  # copy to Secrets.swift and add your key
    ├── dict.txt, conn.txt     # Japanese dictionary (13 MB)
    ├── pinyin.txt             # Chinese dictionary (1 MB)
    ├── next_en/fr/it/es.txt   # next-word lists
    └── emoji.json
web/                           # the first web prototype (Japanese → English only)
```

Files used by **both targets**: `Languages.swift` and `UIText.swift`. In Xcode, select the file and check **Target Membership** on the right.

## Setup

You need a Mac with Xcode and an iPhone. A free Apple ID works, but the app must be reinstalled every 7 days.

1. **Clone** the repository and open `ios/TranslateFlick/TranslateFlick.xcodeproj`.
2. **Add your API key:**
   ```
   cd ios/TranslateFlick/FlickKeyboard
   cp Secrets.swift.example Secrets.swift
   ```
   Then paste your key into `Secrets.swift`. In Xcode, `Secrets.swift` must belong to **FlickKeyboard** only.
3. **Signing:** for both targets (TranslateFlick and FlickKeyboard), go to *Signing & Capabilities* and choose your own Team. If the bundle ID is taken, change `com.picklepori` to your own name in both targets.
4. **App Group:** in both targets, add *App Groups* with the same ID. If you change it, also change `Settings.group` in `Languages.swift`.
5. **URL type:** in the TranslateFlick target → *Info* → *URL Types*, add the URL scheme `translateflick`. The keyboard uses it to open the upgrade screen.
6. Connect the iPhone and press ▶. On the iPhone, trust the developer in *Settings → General → VPN & Device Management*.
7. On the iPhone: *Settings → General → Keyboard → Keyboards → Add New Keyboard → TranslateFlick*. Then tap TranslateFlick and turn on **Allow Full Access** (needed to reach Gemini).

## API key

- The keyboard calls the **Gemini API** (`gemini-3.5-flash-lite`) directly from the phone, using the key in `Secrets.swift`.
- `Secrets.swift` is in `.gitignore`. Before every push, check:
  ```
  git ls-files | grep -i secret
  ```
  This must print nothing.
- If a key is ever pushed, **delete it in Google AI Studio right away** and make a new one. Removing the file from git is not enough.
- **Each team member should use their own key.** The free tier allows about **550 requests a day per project**. Live translation uses one request for each pause in typing.
- Before sharing the app outside the team, the key must move to a server.

## Privacy

- When translation is on, the text you type is sent to Google Gemini. Nothing is saved by the app.
- iPhone never uses a custom keyboard in password fields.
- Japanese and Chinese conversion and word suggestions run on the device.

## Known limits

- Next-word prediction uses small lists (about 1,000 words per language). There is none for Portuguese yet.
- No suggestions yet for Korean, Hindi, Arabic and Vietnamese.
- Payment is not built yet. The upgrade screen says "Coming soon".
- Opening the app from the keyboard uses a workaround. It may not work on every iOS version.
- Translations into each language were checked by AI only. They should be checked by native speakers.

## Licenses of the data

- **Japanese dictionary and emoji readings:** made from [Mozc](https://github.com/google/mozc) (BSD 3-Clause). Emoji order from [emojibase](https://emojibase.dev) (MIT). See `THIRD_PARTY_LICENSES.txt`.
- **Chinese dictionary (`pinyin.txt`):** made from [rime-pinyin-simp](https://github.com/rime/rime-pinyin-simp) (Apache License 2.0). See `pinyin-LICENSE.txt`.
- **Next-word lists (`next_*.txt`):** made from [google-books-ngram-frequency](https://github.com/orgtre/google-books-ngram-frequency) (CC BY 3.0), based on the Google Books Ngram data. See `next-LICENSE.txt`.
