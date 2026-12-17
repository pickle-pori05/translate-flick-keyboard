"""翻訳APIの速さ・料金・自然さを比べるテスト

準備:  pip install openai
       使いたいAPIのキーだけを環境変数に入れる（ないものは飛ばします）
       GEMINI_API_KEY / ANTHROPIC_API_KEY / OPENAI_API_KEY / GROQ_API_KEY
実行:  python api_test.py

出力:  画面        速さと料金のまとめ
       blind.csv   どのAIかを隠した訳。友達に見せて一番自然なものを選んでもらう
       answer.csv  blind.csv の答え
"""
import csv, json, os, random, re, statistics, time
from openai import OpenAI

YEN = 150      # 1ドルの円換算。実行前に今のレートへ
REPEAT = 3     # 1文を何回測るか

# 料金は100万トークンあたりのドル(2026年12月に調べた値)。モデル名と料金は公式ページで確認してください。
APIS = [
    dict(name="Gemini 3.5 Flash-Lite", key="GEMINI_API_KEY", model="gemini-3.5-flash-lite",
         url="https://generativelanguage.googleapis.com/v1beta/openai/", price=(0.30, 2.50), extra={"reasoning_effort": "low"}),
    dict(name="Claude Haiku 5.5", key="ANTHROPIC_API_KEY", model="claude-haiku-5-5",
         url="https://api.anthropic.com/v1/", price=(0.10, 0.50), extra={}),
    dict(name="GPT-6 Luna", key="OPENAI_API_KEY", model="gpt-6-luna",
         url="https://api.openai.com/v1", price=(0.10, 0.50), extra={"reasoning_effort": "low"}),
    dict(name="GPT-OSS 20B (Groq)", key="GROQ_API_KEY", model="openai/gpt-oss-20b",
         url="https://api.groq.com/openai/v1", price=(0.17, 0.36), extra={"reasoning_effort": "low"}),
]

TEXTS = [
    "明日ちょっと遅れるかも", "了解、今向かってる", "課題ヤバい、全然終わんない", "昨日はごちそうさまでした",
    "それはちょっと厳しいかな", "お疲れ！先帰るね", "今度みんなでご飯行かない？", "ごめん、寝てた",
    "マジで助かった、ありがとう", "行けたら行くわ", "今日の授業、何言ってるか全然わからなかった", "その日はバイトだから無理そう",
    "提出が遅れてしまい申し訳ありません", "来週の面談の時間を変更していただけますか", "ご確認よろしくお願いします", "家賃の支払いについて質問があります",
    "お湯が出ないので見てもらえますか", "よろしくお願いします", "微妙だった、期待しすぎたかも", "とりあえず着いたら連絡して",
]

PROMPT = """Translate the Japanese message into natural English in two tones.
polite: to a professor or client. casual: texting a close friend.
Translate the feeling, not each word (ヤバい is rarely "dangerous"). Keep the meaning exact; add and remove nothing.
Return only JSON: {"polite":"...","casual":"..."}
Message: """


def ask(client, api, text):
    """1回翻訳して (最初の文字までの秒, 完了までの秒, ドル, 訳) を返す"""
    start, first, out, usage = time.perf_counter(), None, "", None
    stream = client.chat.completions.create(
        model=api["model"], messages=[{"role": "user", "content": PROMPT + text}],
        stream=True, stream_options={"include_usage": True}, **api["extra"])
    for chunk in stream:
        usage = getattr(chunk, "usage", None) or usage
        piece = chunk.choices[0].delta.content if chunk.choices else None
        if piece:
            first = first or time.perf_counter() - start
            out += piece
    total = time.perf_counter() - start
    result = json.loads(re.search(r"\{.*\}", out, re.S).group())
    cost = None
    if usage:
        # 考える時間のトークンを別に数えるAPIでも漏れないよう、全体から入力を引く
        output = max(usage.completion_tokens, usage.total_tokens - usage.prompt_tokens)
        cost = (usage.prompt_tokens * api["price"][0] + output * api["price"][1]) / 1e6
    return first, total, cost, result


def main():
    answers, rows = {}, []
    for api in APIS:
        if not os.environ.get(api["key"]):
            print(f"飛ばします: {api['name']}（{api['key']} がありません）")
            continue
        client = OpenAI(api_key=os.environ[api["key"]], base_url=os.environ.get("TEST_URL", api["url"]), timeout=30, max_retries=0)
        firsts, totals, costs, errors = [], [], [], 0
        print("測定中:", api["name"])
        for text in TEXTS:
            for _ in range(REPEAT):
                try:
                    first, total, cost, result = ask(client, api, text)
                    answers.setdefault(text, {})[api["name"]] = (result["polite"], result["casual"])
                    firsts.append(first); totals.append(total)
                    if cost is not None:
                        costs.append(cost)
                except Exception as e:
                    errors += 1
                    if errors == 1:
                        print("  最初のエラー:", str(e)[:200])
                time.sleep(0.3)
            if errors >= 5 and not totals:
                break
        if totals:
            slow = sorted(totals)[min(len(totals) - 1, int(len(totals) * 0.95))]
            yen = f"{statistics.mean(costs) * 1000 * YEN:.1f}円" if costs else "不明"
            rows.append((api["name"], statistics.median(firsts), statistics.median(totals), slow, yen, errors))

    print("\nAPI | 最初の文字 | 完了(中央値) | 遅いとき(95%) | 1000回の料金 | 失敗")
    for name, first, total, slow, yen, errors in sorted(rows, key=lambda r: r[2]):
        print(f"{name} | {first:.2f}秒 | {total:.2f}秒 | {slow:.2f}秒 | {yen} | {errors}")

    with open("blind.csv", "w", newline="", encoding="utf-8-sig") as b, open("answer.csv", "w", newline="", encoding="utf-8-sig") as a:
        blind, answer = csv.writer(b), csv.writer(a)
        blind.writerow(["日本語", "記号", "敬語", "カジュアル", "一番自然なら○"])
        answer.writerow(["日本語", "記号", "API"])
        for text, by_api in answers.items():
            items = list(by_api.items())
            random.shuffle(items)
            for mark, (name, (polite, casual)) in zip("ABCDEFGH", items):
                blind.writerow([text, mark, polite, casual, ""])
                answer.writerow([text, mark, name])
    print("\nblind.csv と answer.csv を保存しました。")


if __name__ == "__main__":
    main()
