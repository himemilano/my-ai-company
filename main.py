import os
import sys
import json
import glob
import re
import time
import urllib.request
from html.parser import HTMLParser
from datetime import datetime, timedelta, timezone

# --- ⚙️ タイムゾーンと日付の設定 ---
jst = timezone(timedelta(hours=9))
now = datetime.now(jst)
current_date = now.strftime("%Y-%m-%d")

print("🚀 [ai-company] 自律クローラー内蔵・メインエンジンを起動します...")

# 🛡️ 環境変数 'GEMINI_API_KEY' の存在チェック
if not os.environ.get("GEMINI_API_KEY_MY_AI"):
    print("\n❌ [致命的エラー] 環境変数 'GEMINI_API_KEY_MY_AI' が設定されていません！")
    sys.exit(1)

# 🎛️ プロジェクト切り替え盤の読み込み
if not os.path.exists("active_project.json"):
    print("❌ [環境エラー] ルートに active_project.json が見つかりません。")
    sys.exit(1)

with open("active_project.json", "r", encoding="utf-8") as f:
    proj_config = json.load(f)

# 📂 フォルダパスの自動計算
PROJECT_ROOT = proj_config["project_root"]
KNOWLEDGE_DIR = os.path.join(PROJECT_ROOT, "knowledge")
APP_DIR = os.path.join(PROJECT_ROOT, "geo_master_app")
LOG_DIR = os.path.join(PROJECT_ROOT, "outputs", "dev_logs")
STATE_FILE = os.path.join(LOG_DIR, "development_state.json")

os.makedirs(LOG_DIR, exist_ok=True)


# 🕷️ 標準ライブラリのみで動く超軽量HTMLテキスト抽出器
class HTMLTextExtractor(HTMLParser):
    def __init__(self):
        super().__init__()
        self.result = []
        self.in_skip_tag = False

    def handle_starttag(self, tag, attrs):
        if tag in ['script', 'style', 'nav', 'footer', 'header']:
            self.in_skip_tag = True

    def handle_endtag(self, tag):
        if tag in ['script', 'style', 'nav', 'footer', 'header']:
            self.in_skip_tag = False

    def handle_data(self, data):
        if not self.in_skip_tag:
            text = data.strip()
            if text:
                self.result.append(text)

    def get_text(self):
        return "\n".join(self.result)


# 📖 ローカルMD ＋ 指定URLのWebスクレイピングからハイブリッドにナレッジをロード
def load_project_knowledge_base():
    combined_context = ""
    loaded_count = 0
    
    # 1. ローカルのMarkdownファイルをスキャン
    md_files = glob.glob(os.path.join(KNOWLEDGE_DIR, "*.md"))
    print(f"📂 ターゲット [ {proj_config['project_title']} ] のローカルナレッジをスキャン中...")
    
    for file_path in md_files:
        if "report" in file_path or "log" in file_path:
            continue
        try:
            with open(file_path, "r", encoding="utf-8") as f:
                content = f.read()
                combined_context += f"\n\n=========================================\n"
                combined_context += f"📄 参照ローカルファイル: {os.path.basename(file_path)}\n"
                combined_context += f"=========================================\n"
                combined_context += content
                loaded_count += 1
        except Exception as e:
            print(f"⚠️ ファイル {os.path.basename(file_path)} の読み込みに失敗: {e}")

    # 2. 指定された外部URLから自律スクレイピング（対策B）
    urls = proj_config.get("knowledge_urls", [])
    if urls:
        print(f"🌐 設定された外部Webサイト（計 {len(urls)} 件）から過去問・知識データベースをダウンロード中...")
        for url in urls:
            try:
                # 403ブロックを防ぐために一般的なブラウザのUser-Agentを偽装設定
                req = urllib.request.Request(
                    url, 
                    headers={'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36'}
                )
                with urllib.request.urlopen(req, timeout=15) as response:
                    html_content = response.read().decode('utf-8', errors='ignore')
                
                # HTMLから純粋なテキスト情報を抽出
                extractor = HTMLTextExtractor()
                extractor.feed(html_content)
                web_text = extractor.get_text()
                
                combined_context += f"\n\n=========================================\n"
                combined_context += f"🌐 参照外部Webデータ: {url}\n"
                combined_context += f"=========================================\n"
                combined_context += web_text
                print(f"✨ 外部URLの解析に成功しました: {url[:60]}...")
                loaded_count += 1
            except Exception as e:
                print(f"⚠️ URL {url} からの知識取得に失敗（スキップします）: {e}")
            
    if not combined_context:
        return "プロジェクト固有のナレッジ（.md または URL）が検知されませんでした。"
        
    print(f"🎯 計 {loaded_count} 個のハイブリッド・ナレッジベースを正常にロードしました。")
    return combined_context

shared_knowledge_base = load_project_knowledge_base()

# 📋 開発ステータスの動的管理
def load_state():
    if os.path.exists(STATE_FILE):
        with open(STATE_FILE, "r", encoding="utf-8") as f:
            return json.load(f)
    return {
        "current_app": proj_config["project_title"],
        "status": "CODING_PHASE",
        "current_phase": "仕様書に基づく機能の順次実装フェーズ",
        "completed_features": [],
        "next_target_screen": "未定",
        "history": []
    }

# 🗂️ エンジニアの出力（### FILE: 形式）から実ファイルを書き出す工程
FILE_BLOCK_RE = re.compile(
    r"###\s*FILE:\s*(?P<path>[^\n\r]+)\s*\n```[a-zA-Z0-9_+\-]*\n(?P<code>.*?)```",
    re.DOTALL,
)

def get_task_raw(result, index):
    """CrewAIの結果から index 番目のタスクの生出力を安全に取り出す。"""
    try:
        outputs = getattr(result, "tasks_output", None)
        if outputs and len(outputs) > index:
            return getattr(outputs[index], "raw", "") or ""
    except Exception:
        pass
    return ""

def write_engineer_files(engineer_raw, app_dir, log_dir, date_str):
    """エンジニア出力内の FILE ブロックを app_dir 配下に実ファイルとして書き出す。
    1件も書けなかった場合は、生出力をログに残して成果の消失を防ぐ。"""
    written = []
    app_root = os.path.abspath(app_dir)
    for rel_path, code in FILE_BLOCK_RE.findall(engineer_raw or ""):
        rel_path = rel_path.strip().strip("`").strip()
        norm = os.path.normpath(rel_path)
        if os.path.isabs(norm) or norm == "." or norm.startswith(".." + os.sep) or norm == "..":
            print(f"⚠️ 不正なパスのためスキップしました: {rel_path}")
            continue
        dest = os.path.join(app_root, norm)
        if not os.path.abspath(dest).startswith(app_root):
            print(f"⚠️ アプリフォルダ外への書き込みをブロックしました: {rel_path}")
            continue
        parent = os.path.dirname(dest)
        if parent:
            os.makedirs(parent, exist_ok=True)
        with open(dest, "w", encoding="utf-8") as f:
            f.write(code if code.endswith("\n") else code + "\n")
        written.append(norm)
        print(f"💾 ファイルを書き出しました: {dest}")
    if not written:
        raw_path = os.path.join(log_dir, f"{date_str}_engineer_raw.md")
        with open(raw_path, "w", encoding="utf-8") as f:
            f.write(engineer_raw or "（エンジニアの出力が空でした）")
        print(f"⚠️ FILEブロックが検出できなかったため、生出力を保存しました: {raw_path}")
    return written

state = load_state()
# 🔄 モデル設定（2026-12-03 修正: 主モデルが混雑=503などで失敗したら予備モデルへ自動切替）
PRIMARY_MODEL = "gemini-3.8-flash"
FALLBACK_MODEL = "gemini-3.6-flash"

try:
    from crewai import Agent, Crew, Process, Task, LLM
    _USE_CREWAI_LLM = True
except ImportError:
    from crewai import Agent, Crew, Process, Task
    from langchain_google_genai import ChatGoogleGenerativeAI
    _USE_CREWAI_LLM = False


def make_llm(model_name):
    if _USE_CREWAI_LLM:
        return LLM(model=f"gemini/{model_name}", temperature=0.2)
    return ChatGoogleGenerativeAI(model=model_name, temperature=0.2)


def build_crew(model_name):
    gemini_llm = make_llm(model_name)

    # 💻 AI開発メンバー
    dev_pm = Agent(
        role="アプリ開発総括 PM 兼 COO",
        goal=f"支給された仕様書・Webから取得した専門過去問ナレッジと既存コードを紐解き、{proj_config['project_title']} をストア申請に向けて着実に完成させる",
        backstory="プロジェクト全体の進捗を管理する敏腕マネージャー。無駄な推論ステップは省略し、結論を最短で出すリアリスト。エンジニアに本日の明確な1タスクを切り出すプロ。",
        verbose=True,
        llm=gemini_llm,
        max_rpm=3,
    )

    flutter_engineer = Agent(
        role="シニア Flutter/Dart 開発エンジニア",
        goal=f"PMの指示に基づき、{proj_config['project_title']} のソースコードや設定ファイルを拡張・修正・新規作成する",
        backstory="FlutterとDart言語の申し子。指示された専門ナレッジのエビデンスやロジックを、バグのないクリーンなコードとして完全に実装する技術者。",
        verbose=True,
        llm=gemini_llm,
        max_rpm=3,
    )

    store_qa_specialist = Agent(
        role="ストア申請 兼 QA（品質保証）責任者",
        goal="書かれたコードが仕様書および専門知識の要件を満たしているか、また将来的なストア審査を突破できる構成かを検証する",
        backstory="数々のアプリをストアに一発合格させてきた品質の鬼。専門用語ロジックの間違いや、不要な外部URLが含まれていないかを厳しくテストし、成果物を最終承認する砦。",
        verbose=True,
        llm=gemini_llm,
        max_rpm=3,
    )

    # 🚀 タスクの定義
    task1 = Task(
        description=f"""
【最重要：開発対象アプリ】: {proj_config['project_title']}
【ソースコードおよび関連ファイル配置エリア】: {APP_DIR} 内のすべて
【ハイブリッド・ナレッジベース（外部Webの地質調査過去問解説を含む）】:\n{shared_knowledge_base}

現在の開発ステート（{state['current_phase']}）および上記フォルダ内の既存コードを確認してください。
本日開発・修正すべき『具体的なFlutterの1画面、または1つのロジック』を厳選して決定し、エンジニアに {APP_DIR} 内のどのファイルをどう修正すべきか指示を出してください。
""",
        expected_output="本日の詳細な開発仕様指示書",
        agent=dev_pm
    )

    task2 = Task(
        description=f"""PMの指示、および先述の仕様書・専門ナレッジの内容を基に、アプリに必要なDartコード等を正確に実装・修正してください。

⚠️【出力形式：厳守】
作成・修正するファイルごとに、以下の形式で出力してください。
### FILE: lib/main.dart
```dart
（ファイルの全文。省略・要約は禁止）
```
- パスは {APP_DIR} からの相対パスで書くこと（例: lib/main.dart、lib/data/cards.json、pubspec.yaml）。
- 既存ファイルの修正でも、差分ではなく「ファイル全文」を出力すること。
- コードの前後の説明文は最小限にすること。システムがこの形式を機械的に読み取り、実際のファイルとして書き出します。
""",
        expected_output="### FILE: 見出し＋コードブロック形式で出力された、実装または修正されたファイル全文一式",
        agent=flutter_engineer
    )

    task3 = Task(
        description=f"""
エンジニアが実装したコードをレビューし、仕様書や専門知識のロジック通りに作られているかチェックしてください。
最後に、次回の出勤メンバーへの『明日の引き継ぎ事項』をまとめてください。

⚠️【超重要：日付の厳守】
本日のリアルな日付は【 {current_date} 】です。
生成する「QA合格承認ログ」の承認日や、「明日への引き継ぎメモ」の日付には、過去の古いいかなるテンプレートの日付（2023年など）も決して使わず、必ず本日の日付【 {current_date} 】を正確に記載してください。
""",
        expected_output="本日の日付が正しく記載された、QA合格承認ログおよび明日への引き継ぎメモ",
        agent=store_qa_specialist
    )

    # 🌐 チーム結成
    return Crew(
        agents=[dev_pm, flutter_engineer, store_qa_specialist],
        tasks=[task1, task2, task3],
        process=Process.sequential,
        verbose=True,
        max_rpm=4
    )


def run_and_save(model_name):
    dev_crew = build_crew(model_name)
    result = dev_crew.kickoff()

    # 成果（本日の開発日報）の保存
    report_file = os.path.join(LOG_DIR, f"{current_date}_development_report.md")
    with open(report_file, "w", encoding="utf-8") as f:
        f.write(str(result))

    # 🗂️ エンジニア（2番目のタスク）の成果コードを実ファイルとして書き出す
    engineer_raw = get_task_raw(result, 1)
    written_files = write_engineer_files(engineer_raw, APP_DIR, LOG_DIR, current_date)
    with open(report_file, "a", encoding="utf-8") as f:
        f.write("\n\n## 🗂️ 本日書き出したファイル\n")
        if written_files:
            for p in written_files:
                f.write(f"- {p}\n")
        else:
            f.write("- （FILE形式で書き出せたファイルはありません。生出力は engineer_raw ログを参照）\n")

    # ステートを更新して保存
    state["status"] = "CODING_PHASE"
    state["current_phase"] = "仕様書に基づく機能の順次実装フェーズ"
    state.setdefault("history", []).append({"date": current_date, "written_files": written_files})
    for p in written_files:
        if p not in state.setdefault("completed_features", []):
            state["completed_features"].append(p)

    with open(STATE_FILE, "w", encoding="utf-8") as f:
        json.dump(state, f, ensure_ascii=False, indent=4)

    print(f"🎉 💾 [ai-company] 業務が正常に完了しました。成果物: {report_file}")


print(f"\n📱 [ai-company] プロジェクト「{proj_config['project_title']}」の自律開発を開始します。")

# 🔁 リトライ強化版 (2026-12-03 適用、2026-12-06 に3試行へ調整): 503混雑の波が引くのを待って粘る。
# 試行順: 3.8-flash → 3.8-flash → 3.6-flash、試行間は300秒(5分)待機。
# 1回の失敗で即あきらめず、合計3試行・最大約10分の待機で抜ける確率を上げる。
# 試行回数は無料枠(1日20回)に収まるよう3回を上限とする(2026-12-06 Felice承認の設計)。
# 注意: 失敗がPMの最初のGemini呼び出し(早期503)の場合に有効。途中で進んでからの
# 失敗で繰り返すと無料枠(1日20回)を多く使うので、その場合は連打せず様子を見ること。
RETRY_MODELS = [PRIMARY_MODEL, PRIMARY_MODEL, FALLBACK_MODEL]
RETRY_WAIT_SECONDS = 300
last_error = None
for attempt_no, model_name in enumerate(RETRY_MODELS, start=1):
    try:
        print(f"\n▶️ 試行 {attempt_no}/3: モデル {model_name} で実行します。")
        run_and_save(model_name)
        break
    except Exception as e:
        last_error = e
        print(f"\n⚠️ 試行 {attempt_no}/3: モデル {model_name} で失敗しました: {e}")
        if attempt_no < len(RETRY_MODELS):
            next_model = RETRY_MODELS[attempt_no]
            print(f"🔁 {RETRY_WAIT_SECONDS}秒待機して、次は {next_model} で再実行します。")
            time.sleep(RETRY_WAIT_SECONDS)
        else:
            print(f"\n🚨 [緊急停止] Major Error または API制限が発生しました。: {last_error}")
            sys.exit(1)
