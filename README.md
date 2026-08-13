# 🎓 هوش‌یار (Hooshyar)

**AI-powered exam & adaptive-learning system for Iranian high schools** — exam generation, automatic grading (تستی + تشریحی), per-lesson analytics, and personalized study plans, built for the Konkur/امتحانات نهایی reality where school grades carry 60% of university admission.

> هوش (intelligence) + یار (companion) = Hooshyar

---

## What's in this repo

| File | Layer | What it is |
|---|---|---|
| `hooshyar_backend.py` | **API** | FastAPI + SQLite backend: auth, exam generation (with **per-teacher subject scoping**), Gate-A approval, publish, attempts (Konkur negative-marking formula), tashrihi rubric grading, mastery, planner, class heatmap |
| `hooshyar_questions.py` | Data | **Auto-generated** from the prototype — full school curriculum: 15 subjects · 119 lessons · 318 bank MCQ + 5 tashrihi (دورهٔ اول متوسطه: علوم+ریاضی هفتم/هشتم/نهم + دهم/یازدهم/دوازدهم) + 20 deterministic calculator templates |
| `tools/export_questions.js` | Tool | Single-source exporter: edits go in `hooshyar-prototype.html`, then `node tools/export_questions.js` regenerates the backend data |
| `hooshyar-prototype.html` | **Frontend** | Self-contained Persian RTL app — works fully **offline** (in-browser engine) and **online** (connects to the API). Boss/teacher/student panels |
| `hooshyar-blueprint.md` | Docs | Product & technical blueprint (architecture, data model, modules, risks) |
| `hooshyar-roadmap.md` | Docs | 12-month execution plan on the Iranian academic calendar with 4 Go/No-Go gates |
| `hooshyar-tests.js` | Tests | 267 assertions for the frontend engine (`node hooshyar-tests.js`) |
| `tests/e2e_browser.js` | Tests | 165 jsdom browser-flow assertions (`bash tests/run-e2e.sh`, self-installs jsdom) |
| `test_hooshyar_backend.py` | Tests | 20 API tests (`pytest`) |

## Quick start

**Easiest (2 seconds):** double-click **`hooshyar-prototype.html`** — it runs fully offline in any browser. Log in with the on-screen quick-pick buttons: 🏢 `admin` · 🧑‍🏫 `teacher`…`teacher11` · 🎒 `stu0`…`stu17` — password `1234` everywhere. Data auto-saves in the browser (localStorage).

### 1. Backend

```bash
pip install -r requirements.txt   # or: pip install fastapi "uvicorn[standard]" pytest httpx
uvicorn hooshyar_backend:app --port 8000
# interactive docs → http://localhost:8000/docs
```

Demo credentials: teachers `t1`..`t11` (one per subject — `t10` علوم و `t11` ریاضی دورهٔ اول متوسطه, each scoped to their own درس) · students `s0`..`s17` (2 per class × 9 classes) · boss `b1`.

### 2. Frontend

Open **`hooshyar-prototype.html`** in any browser — no build step.
- **Offline mode** (default): everything runs in the browser; use 🔁 تغییر کاربر to play teacher/student roles, load demo data, take exams.
- **Online mode**: on the آزمون‌ساز tab, enter `http://localhost:8000` + uid (`t1` or `s0`…), hit اتصال. Now exams, grading and plans are served by the backend.

### 3. Docker (optional)

```bash
docker compose up --build
```

## Verified end-to-end demo loop

1. Teacher generates exam → **Gate A blocks publish** until AI questions approved ✅
2. Teacher approves → publishes → student sees it in آزمون‌های منتشرشده
3. Student takes exam (تستی + تشریحی) → server grades with official formula `((صحیح×3 − غلط) × 100) / (کل×3)`
4. Mastery updates per lesson → adaptive weekly plan regenerates (weakness × ضریب × forgetting)
5. Teacher's class dashboard shows the real heatmap + psychometric flags (bad questions, trap options)

## Run tests

```bash
node hooshyar-tests.js              # frontend engine (267)
bash tests/run-e2e.sh               # full browser flows in jsdom (165)
python3 -m pytest test_hooshyar_backend.py -q   # API (20)
```

### 🔀 Anti-cheat shuffle + 🖨 printable student report card

- **ضد تقلب (per-student shuffle):** every student who joins an online exam receives their own **question order + option order**, derived deterministically from `(exam | student)` — a refresh re-opens the SAME personalised sheet, neighbours can't copy, and grading stays exact because the key travels with its options (unit-pinned: no question lost, permutations valid, fully-correct sheet still scores 100٪). جامع exams keep their دفترچه subject blocks (shuffle only *inside* each درس, like real Konkur booklet codes); تشریحی items stay last; the teacher's A4 print + paper/OMR flow keeps the canonical sheet; server exams stay canonical for answer alignment (roadmap).
- **🖨 کارنامهٔ چاپی دانش‌آموز:** one A4 report for parents & the student file — summary stats (آزمون‌ها، میانگین درصد، مباحث بحرانی), published-exam table with rank-in-class, per-lesson mastery with last-practice age, تراز تخمینی (labelled درون‌مدرسه‌ای), honesty footer (روبریک تشریحی + فرمول رسمی کنکور) and signature lines. Students get **«چاپ کارنامهٔ من»** under «نتایج من»; staff get a per-student 🖨 button inside class leaderboards (students never see the staff button — pinned in E2E). Zero-exam students still get a graceful one-pager.

### ✍️ Exam-composition modes (تستی / تشریحی / ترکیبی) + printable weekly plan

- **نوع آزمون selector** in the teacher builder: **ترکیبی** (MCQs + ۱–۲ نهایی-style riders, the default) · **فقط تستی** (کنکور-style practice, zero essays) · **کاملاً تشریحی — بدون تستی** (امتحانات نهایی style, zero MCQs). Essay-only exams pull verified bank tashrihi first; when the bank runs dry, the SimulatedLLM writes process-focused drafts (توضیح/مثال/مراحل — no invented facts) that **wait in the Gate-A approval queue** like any AI question. Grading a zero-MCQ exam uses the rubric mean (never 0/NaN), teacher overrides re-sync the headline percent, and the exam room + paper printout explain the essay-only mode. Post-publish titles are flagged «آزمون تشریحی». Server parity: `POST /exams/generate` accepts `kind: mix|mcq|tashrihi` with the same rules.
- **🖨 چاپ برنامهٔ هفته** on the student plan now actually prints the plan: it renders a dedicated A4 sheet (student/class header, day-by-day tasks with minutes + ★ priority, rest days, parent/teacher signature lines) into the print area first. (Bugfix: the button used to fire `window.print()` raw — the print stylesheet only shows `#printarea`, which still held the last *exam* sheet or nothing.)

### 🎯 Target class per exam + real Konkur questions

- **Target classes:** teacher publish dialog (checkboxes) and boss جامع (select) can publish to specific class(es) among the nine; students of other classes never see the exam; results/manual entry/ranks are scoped inside the target group (📌 badges everywhere) and participation denominators follow the target group (targetCount), not a hardcoded roster size. No selection = whole school.
- **Real Konkur import:** verified questions harvested from the internet (gama.ir typed pages with official-style answers+explanations) live in the bank with `k:1, y:1404` metadata and 🎓 کنکور سراسری badges in the preview. Honest scale story: mass sources are PDF/image/rate-limited → the scalable channel is **📥 bulk paste-import** in the teacher panel: `سؤال * گزینه۱..۴ * شمارهٔ صحیح` per line, straight into the draft basket (teacher stays the Gate-A approver).

### Brand & classes — هفتم تا دوازدهم (۹ کلاس)

The app is branded **TA — دستیار هوشمند معلم (Teacher Assistant)**. Students belong to **nine** real classes, each a separate group of 2 demo students:
`هفتم · هشتم · نهم` (دورهٔ اول متوسطه) + `دهم تجربی · یازدهم تجربی · دوازدهم تجربی · دهم ریاضی · یازدهم ریاضی · دوازدهم ریاضی` (دورهٔ دوم). The boss panel compares all nine; new students pick one of the nine; backend seeds mirror the same scheme.

**دورهٔ اول متوسطه curriculum** — lesson lists taken from the official آموزش‌وپرورش textbooks (علوم تجربی و ریاضی، ۱۴۰۳-۱۴۰۴): 6 subjects (`olum7/8/9`, `riazi7/8/9`) × 5 textbook chapters + 59 authored questions + 3 new generator templates (جمع اعداد صحیح علامت‌دار، aᵐ×aⁿ، فیثاغورث). Two new teacher accounts (`teacher10` علوم، `teacher11` ریاضی — each scoped across its three grades). **Grade-scoped curriculum everywhere:** seeded profiles, plan pages and any lesson list only cover the student's own grade — a هفتم kid never sees زیست‌شناسی دوازدهم content. Draft baskets are teacher-scoped too (a zist teacher's draft never rides into the علوم teacher's exam).

All destructive/confirm flows (delete student, blank-exam finish, clear data) use a **custom in-app modal** — the native browser dialog is blocked inside sandboxed previews, which previously made buttons look dead.

### آزمون جامع کنکوری (boss one-click, end-of-year)

The boss panel can publish a school-wide **آزمون جامع کنکوری** in one click: configurable per-subject counts (زیست/شیمی/فیزیک/ریاضی, defaults 8/8/6/6), all تستی, questions grouped by subject like the real دفترچه. Same school rules apply (one attempt + join window). After finishing, each student's report stores a per-subject درصد (official negative formula) + **تراز تخمینی** (documented demo mapping ۱۰۰۰…۱۰۰۰۰, in-school comparison only) — shown in «نتایج من» as کارنامهٔ جامع and in the boss panel as a school results table with ranks and averages.

### Memory & backup (۳ لایه)

1. **localStorage** — every mutation auto-saves; refresh loses nothing on the same device (in sandboxed previews the browser may block storage → use layer 2).
2. **Backup file** — boss panel downloads `hooshyar-backup.json` (full state) and can restore it anywhere (`exportState`/`importState`, roster rebuilt authoritatively).
3. **Server DB (production)** — the same state lives in PostgreSQL behind `hooshyar_backend` so every device sees one truth; the `apiFetch` sync point is already in place.

### Admin roster management (new school year)

The boss panel (🏢 مدیر) includes **مدیریت دانش‌آموزان**: remove graduates and add newcomers each year. New accounts log in immediately (default pass `1234`); deletions wipe account + history + exam results; ids are monotone (`stuSeq`) so a graduate's username is never reused. Roster changes persist across refresh via `state.stuExtra` / `state.stuRemoved`, and every student list (results, manual paper-score entry, login quick-pick) reads the live roster.

## Architecture (blueprint §4)

```
PWA (this HTML)  ──REST──>  FastAPI  ──>  PostgreSQL/SQLite
                              │
                    LLM adapter interface ──> today: SimulatedLLM (templates)
                              │              prod: self-hosted vLLM + textbook RAG
                              └── sanctions-resilient: no foreign API in the critical path
```

**Production swaps** (marked in code): LLM adapter → vLLM · SQLite → PostgreSQL+pgvector · manual OMR entry → OpenCV scanning · keyword tashrihi grading → LLM rubric grading.

## Trust rules (non-negotiable, from the roadmap)

- **Gate A**: no AI-generated question reaches students before a teacher approves it — enforced server-side (publish returns `400`).
- Teachers approve/edit all AI grades (تشریحی review queue).
- Student answers never include answer keys; keys never leave the backend.

---

*Built as a phased MVP: Phase 0 content engine → Phase 1 exam loop → Phase 2 adaptive analytics → Phase 3 LLM grading & OMR at scale.*
