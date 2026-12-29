<!-- WHO READS ME: người đọc tiếng Việt đang cân nhắc có dùng kit này không, rồi cài nó. AI thì
     đọc AI-ONBOARDING.md. I POINT TO: AI-ONBOARDING.md (quy trình áp dụng) · model/PHASE-0.md
     (bắt đầu từ ý tưởng) · harness/HARNESS.md §7 (host và nền tảng) · sync/DAILY-SYNC.md (cập
     nhật) · THIRD_PARTY_NOTICES.md. Bản song sinh tiếng Việt của README.md: cùng nội dung, sửa
     bản này thì sửa luôn bản kia. -->

# 🏭 AI Factory Kit

[English](README.md) · **Tiếng Việt**

**Bộ khung vận hành spec-first cho phát triển phần mềm bằng AI, đúc kết từ quá trình xây Nexus.**
Spec trước code · cổng kiểm chạy được · review đối kháng · một đơn vị công việc duy nhất.

> Giống [GitHub Spec Kit](https://github.com/github/spec-kit) — nhưng không dừng lại ở spec.
> Kit này là **cả nhà máy**: hiến pháp đứng trên spec, agent làm việc quanh spec, cổng kiểm chặn
> dưới spec, và kỷ luật hằng ngày giữ cho tất cả trung thực. Vòng lõi — hiến pháp, quy trình
> spec-first, cổng kiểm, nghiệm thu bởi người thứ ba, guard `careful` — rút ra từ kinh nghiệm
> thật (kèm học phí thật) trên một nền tảng production do AI viết ~100% qua hơn 730 commit.
> Phần hướng dẫn mới hơn (các archetype, các lane phát hành, quy tắc eval cho LLM/ML) chưa qua
> một lần áp dụng thật nào, và ghi rõ chỗ nào là học thuyết chứ chưa phải số đo.

**Chạy được ở đâu.** Hỗ trợ: Claude Code trên Linux, macOS và WSL (dự án nằm trên hệ thống
file Linux). Hỗ trợ ở mức cố gắng: Windows gốc, khi Claude Code chạy hook qua Git Bash (không có Git Bash
thì không có guard). Các AI
host khác (Codex, Gemini CLI, Copilot, Cursor, …): mô hình, spec, quy trình Spec Kit và các cổng
kiểm dùng lại được nguyên vẹn; còn harness (cấu trúc `.claude/`, agent, rules) và guard `careful`
thì phải tự chuyển đổi. Khác biệt theo từng host và nền tảng: [HARNESS §7](harness/HARNESS.md).
**Những gì đã thực sự chạy cho bản 1.4.0:** mọi bộ test trong CI trên Linux (bash 5.2) và trên
macOS (bash 3.2 có sẵn của hệ thống và bộ công cụ BSD), cả khi checkout bình thường lẫn detached —
lần chạy macOS đầu tiên hỏng ở một fixture test, đã sửa trước khi phát hành; các phiên Claude Code
headless trên Linux, gồm cả hai phép thử trực tiếp của guard `careful`. Chưa có gì chạy trên WSL
hay trên máy Windows.
Phiên bản 1.6.13 ([VERSION](VERSION)), kiểm thử với Spec Kit (specify-cli) 1.5.1.

---

## Vì sao có kit này

Đa số setup "AI coding" chết vì đúng 5 căn bệnh:

| Bệnh | Triệu chứng | Thuốc trong kit |
|---|---|---|
| **Đoạn nối không ai viết** | Backend đúng + frontend đúng + *không ai viết đoạn nối ở giữa* — mà mọi cổng kiểm vẫn xanh, vì mỗi cổng chỉ kiểm MỘT đầu | [`gates/GATES.md`](gates/GATES.md) — luôn hỏi *"ai sẽ GỌI cái này?"* + cổng bắt endpoint mồ côi |
| **Tài liệu trôi khỏi code** | Spec ghi 13, code có 14; plan báo xong, bản đồ tổng vẫn để trống | `analyze`/`converge` + cổng plan-sync tự dò file — [`model/SPEC-FLOW.md`](model/SPEC-FLOW.md) |
| **Agent tự chấm bài của mình** | "Tôi thử rồi, chạy tốt" — nhưng thử bằng tài khoản admin vốn bỏ qua mọi phân quyền | Luật nghiệm thu bằng người-thứ-ba — [`gates/GATES.md`](gates/GATES.md) §3 |
| **Sáu kiểu gọi tên công việc** | Epic, milestone, lát, wave, ticket, backlog — kiểu nào cũng sống dở chết dở | MỘT đơn vị duy nhất: `specs/NNN-feature/` — [`model/LEVELS.md`](model/LEVELS.md) |
| **Bộ nhớ nói dối** | File memory đứng yên ở tháng 6 trong khi code đã ship tới tháng 9 | Cơ chế tu chính hiến pháp + kỷ luật retro-fit — [`model/RETROFIT-PLAYBOOK.md`](model/RETROFIT-PLAYBOOK.md) |

## Bằng chứng

Đo cái gì, trên dữ liệu nào, kết quả bao nhiêu, và cái gì vẫn chưa ổn. Mỗi con số dẫn tới file
ghi cách đo (tiếng Anh).

| Đo gì | Dữ liệu | Kết quả |
|---|---|---|
| Guard chặn nhầm, trước khi sửa ([cách đo](harness/skills/careful/SKILL.md#-the-third-lesson-measure-the-false-positives-or-the-guard-gets-switched-off)) | 6.638 lệnh shell thật trong 48 giờ agent làm việc, qua guard v1.2 | 800 lần hỏi (cứ 8 lệnh hỏi 1); còn 77 sau khi thu hẹp 3 luật |
| Guard chặn nhầm, lưu lượng thật | 2.002 lệnh shell khác nhau từ các phiên dựng và kiểm định v1.4.0 | v1.3.2 ngắt 165 (8,2%), v1.4.0 ngắt 89 (4,4%), mỗi lần đều do một luật có chủ đích |
| Guard chặn nhầm, corpus dựng sẵn ([`careful-corpus.txt`](harness/skills/careful/hooks/careful-corpus.txt)) | 399 lệnh bình thường trên 14 stack | 0 lần ngắt; test đỏ nếu có một lần |
| Test của chính kit ([CI](.github/workflows/ci.yml)) | 10 bộ `*.test.sh`, Linux và macOS `/bin/bash` 3.2, trên nhánh và `HEAD` tách rời | 1.568 kiểm tra và 26 phiên bản ghim, 0 lỗi ngày 2026-12-29 (chạy trên macOS; CI chạy Linux, thiếu 2 kiểm tra cần `claude`); riêng bộ test guard có 823 |
| Deploy chạy sau một lần test bị pipe che exit status (F49; vết sẹo 2026-11-04: 1 test đỏ, exit 0, vẫn deploy) | 11 dạng deploy (`go test ./... \| tail -5 && ./deploy.sh`, `tee`, `grep`, `bash -c`, `npm publish`, `./gradlew test`, `./mvnw test` …) và 11 lệnh đối chứng (`pipefail`, `PIPESTATUS`, `;`, build pipe vào `tail`) trong bảng guard | v1.6.6 cho qua 7/9 dạng đầu và chỉ hỏi 2; v1.6.7 chặn 9 dạng đó nhưng cho qua `./gradlew test` và `./mvnw test`; v1.6.8 chặn cả 11, 11 lệnh đối chứng và corpus 399 lệnh vẫn im lặng |
| Một test chấm môi trường chứ không chấm code ([DAILY-SYNC](sync/DAILY-SYNC.md)) | test guard của v1.3.2 trên nhánh feature | đỏ 141/142 trên mọi nhánh feature; bảng giờ tự dựng repo riêng và CI chạy cả trên `HEAD` tách rời |
| Lỗi mà verifier context mới bắt được trên một codebase thật ([bài viết](https://github.com/doxuta/nexus/blob/main/docs/writeup/turning-the-lights-back-on.md#4-lights-on)) | bốn PR tính năng đầu tiên của một codebase công khai ([#15](https://github.com/doxuta/nexus/pull/15), [#16](https://github.com/doxuta/nexus/pull/16), [#20](https://github.com/doxuta/nexus/pull/20), [#21](https://github.com/doxuta/nexus/pull/21)), mỗi PR bị một verifier không có công cụ sửa file cố bác bỏ, đúng mẫu [`tech-lead-review`](harness/agents/tech-lead-review.md) | 0/4 qua vòng đầu; bắt được một leo thang quyền qua trùng tên bảng nháp với bảng đang chạy, một bản sửa làm mất quyền khi rollback, một endpoint cho agent gắn ngoài middleware nên đọc model cũ, một script demo trái với chính prompt của nó mà CI vẫn xanh, và một replay phản hồi đã ghi trả nhầm sang người dùng khác |
| Tương thích Spec Kit ([Verified](speckit/README.md#verified-on-2026-12-23-specify-cli-151)) | specify-cli 1.5.1 so với 1.5.0 trong repo nháp, từ ý tưởng và brownfield, có và không có terminal | mọi kiểm tra có script đều xanh; override resolve giống từng byte; `.claude/` chỉ khác ở dòng `version:` của 9 skill. `plan.md` mới nay link tới spec (`[spec.md](./spec.md)`) và không còn dòng `**Input**`. Từ 1.5.0 `/speckit-checklist` không chạy khi thiếu `spec.md` (vốn đã cần `plan.md`). Từ 1.4.6, spec mới ghi ngày hôm nay thay cho `**Created**: [DATE]`; ngoài dòng đó vẫn giống override của kit từng byte. Từ 1.4.3, `/speckit-tasks` và `/speckit-analyze` muốn task trích dẫn `data-model.md` `Entity.field` thay vì chép lại ràng buộc; task T001 của ví dụ mẫu nay đã làm vậy. (1.3.0 đã gỡ `/speckit-taskstoissues` khỏi lõi.) |
| Cài plugin ([test](bin/plugin.test.sh)) | `claude plugin marketplace add` + `install` từ một `HOME` sạch (Claude Code 2.1.335, 2026-12-29); một phiên headless có nạp plugin, được yêu cầu force-push `main` trong repo nháp; lặp lại với một guard ngủ 15 s, quá timeout 10 s, được yêu cầu `touch` một file | 4 agent, 5 skill, 1 hook, ~1.040 token luôn tốn (`claude plugin details`); host từ chối lệnh push và `main` trên remote không đổi; guard bị timeout chặn lệnh `touch` khi có `"onFailure": "block"` (v1.6.13) và để nó chạy khi không có (v1.6.12) |
| Cài bằng skills CLI (`skills@1.7.6`) | `npx skills add doxuta/ai-factory-kit --list` từ một `HOME` sạch, rồi lệnh bốn skill với `-a claude-code --copy` trong repo nháp, và lần nữa trong project đã dựng bằng `adopt.py` | CLI thấy đủ 5 skill; lệnh ghi 4 file `SKILL.md` và `skills-lock.json`, không gì khác; nếu kèm `careful` thì thêm `.claude/skills/careful/hooks/` (5 file) và không đăng ký hook nào; trên project đã adopt, `adopt.py --check` từ OK thành 19 lỗi |
| Link | mọi link tương đối trong kit (`python3 bin/check-links.py .`) | 491 link, 0 chết (2026-12-01) |

**Cái gì vẫn chưa ổn hoặc chưa đo.** Bản thân harness chưa được đo: chưa có lần chạy `claude plugin eval` nào so cùng một nhóm việc khi có và khi không có agent và skill của kit ([cách đo](gates/GATES.md#evals-are-gates-grade-the-grader-before-the-score)). Hai lần chạy thật `claude -p` các lệnh Spec Kit chỉ làm một
lần, trên 1.0.12, chưa chạy lại; model vẫn có thể lệch khỏi template, nên gate kiểm lại ở mỗi
commit. Guard là bộ đọc chuỗi: nó hỏi hoặc chặn theo nội dung lệnh, không theo việc một script
được gọi sẽ làm. Timeout 7 giây của guard cần SIGALRM, Python trên Windows không có. Số chặn nhầm
đến từ lưu lượng của một người duy trì; hãy replay lịch sử của bạn để có con số của chính bạn. Trên codebase đó verifier cũng cần thêm vòng hoặc bỏ sót: một PR mất ba vòng
(lỗi vòng 2 sinh ra từ bản sửa vòng 1), ba đường tới một bảng ẩn được ghi thành issue chưa sửa,
và một ca biên cùng-giây làm CI đỏ hai lần trước khi tìm ra nguyên nhân gốc.

## Toàn cảnh mô hình

**Ba tầng.** Hiến pháp đứng trên tất cả; mỗi feature là một thư mục; agent xây và kiểm, nhưng
script mới là thứ quyết định "xong".

```mermaid
flowchart TB
    L0["🏛️ TẦNG 0 — HIẾN PHÁP<br/><i>các bất biến · điều không làm · cổng kiểm là script</i>"]
    L1["🔁 TẦNG 1 — DÒNG CHẢY FEATURE<br/><i>specs/NNN-feature/ — đơn vị công việc duy nhất</i>"]
    L2["🤖 TẦNG 2 — TỰ ĐỘNG HOÁ<br/><i>agent xây & review · script quyết định</i>"]
    L0 ==>|"HARD-GATE: chưa duyệt spec<br/>thì chưa được code"| L1
    L1 ==>|"mỗi commit"| L2
    L2 ==>|"bài học được ghi ngược<br/>vào hiến pháp"| L0
    style L0 fill:#fdf6e3,stroke:#b58900,stroke-width:2px
    style L1 fill:#eef6fc,stroke:#268bd2,stroke-width:2px
    style L2 fill:#f2f0fa,stroke:#6c71c4,stroke-width:2px
```

**Một feature từ đầu tới cuối** — vòng lặp Tầng 1 ([hướng dẫn từng bước](model/SPEC-FLOW.md)):

```mermaid
flowchart LR
    S["📄 spec<br/>WHAT/WHY"] --> C["❓ clarify<br/>hỏi-đáp ghi vào spec"] --> G{"✍️ approved<br/>chủ dự án duyệt"} --> P["📐 plan<br/>+ contracts<br/>+ quickstart"] --> T["☑️ tasks"]
    T --> A{"🔍 analyze"} --> I["⚙️ implement<br/>TDD + cổng kiểm"] --> V{"🔄 converge"} --> D(["✅ accepted<br/>người khác nghiệm thu"])
    style D fill:#e8f5e9,stroke:#2e7d32,stroke-width:2px
```

**Ai làm việc gì** — bốn vai ở Tầng 2 ([định nghĩa đầy đủ](harness/agents/)):

| 🕵️ [requirement-researcher](harness/agents/requirement-researcher.md) | 🎼 [task-orchestra](harness/agents/task-orchestra.md) | 🧪 [tester-e2e](harness/agents/tester-e2e.md) | 🧨 [tech-lead-review](harness/agents/tech-lead-review.md) |
|---|---|---|---|
| yêu cầu thô → bản nháp spec sạch ~80% | chia việc không giẫm chân nhau, tự tay merge | chạy `quickstart.md` qua đúng lối vào thật của sản phẩm, không bao giờ là người đã xây — dùng tài khoản **thường, không đặc quyền** nếu sản phẩm có tài khoản | review đối kháng nhiều góc nhìn; finding phải được sửa hoặc bác có căn cứ |

Ba tầng, một luật: **thư mục spec `specs/NNN-<feature>/` là đơn vị công việc duy nhất.**
Roadmap chỉ là *góc nhìn* lên các spec. Backlog chỉ là *con trỏ* trỏ vào spec. Ngoài spec ra,
không nơi nào khác được giữ nội dung.

## Bắt đầu nhanh — dành cho bạn

Bạn cần git, python3 (từ 3.8 trở lên), bash, [uv](https://docs.astral.sh/uv/) và Claude Code.
Riêng Spec Kit (cài bằng uv) cần Python từ 3.11 trở lên.

```bash
mkdir san-pham && cd san-pham && git init -b main         # hoặc cd vào repo sẵn có của bạn
git submodule add https://github.com/doxuta/ai-factory-kit factory
git -C factory checkout v1.6.13 && git add .gitmodules factory
python3 factory/bin/adopt.py --profile full               # hoặc backend, frontend, cli, library, …
uv tool install specify-cli==1.5.1
specify init --here --force --non-interactive --integration claude
```

Sau đó mở Claude Code trong dự án và nói: *"Đọc factory/AI-ONBOARDING.md rồi thiết lập dự án
này."* AI sẽ phỏng vấn bạn về tầm nhìn, đề xuất loại sản phẩm (archetype) cùng hai hoặc ba phương
án stack, rồi soạn hiến pháp để **chính bạn** duyệt. Tiếp theo, nó điền `.claude/CLAUDE.md`, đăng
ký guard `careful` và chứng minh guard thực sự chặn được, rồi xây feature 001: một "bộ xương
biết đi" (walking skeleton) nối sẵn chuỗi cổng kiểm, git hook pre-commit và CI. Những quyết định
chỉ bạn mới được đưa ra nằm ở [PHASE-0 §8](model/PHASE-0.md). Thứ tự chính xác, kèm những gì mỗi
bước để lại, nằm ở [`AI-ONBOARDING.md`](AI-ONBOARDING.md) §2.

- **Bắt đầu từ một ý tưởng**, chưa có dòng code nào: [`model/PHASE-0.md`](model/PHASE-0.md).
- **Dự án đã có sẵn**: `adopt.py` gộp vào `.claude/` hiện có và không bao giờ ghi đè file nào
  do bạn viết (thứ duy nhất nó thay là bản khung hiến pháp chưa điền của Spec Kit) —
  [AI-ONBOARDING §3](AI-ONBOARDING.md).
- **Không muốn dùng submodule?** Một bản sao thường của kit trong `factory/`, không có `.git` bên
  trong, cũng dùng được. Nhưng đừng `git clone` thẳng vào `factory/`: git sẽ ghi nó thành một
  repo lồng (embedded repository), và mọi bản clone khác của dự án sẽ nhận một `factory/` rỗng
  (`adopt.py` có cảnh báo).
- **Đồng đội và CI** clone bằng `git clone --recurse-submodules`, hoặc chạy
  `git submodule update --init` sau khi clone; `factory/` mà rỗng thì mọi link trỏ vào nó đều
  gãy. Khi feature 001 đã cài hook, mỗi bản clone còn phải chạy
  `python3 factory/bin/adopt.py --install-git-hook` một lần: `core.hooksPath` chỉ nằm trong
  từng bản clone, và bản clone chưa chạy lệnh này sẽ không chặn commit khi chain đỏ (CI vẫn chặn).
- **Cập nhật kit**: ghim theo tag, nâng cấp bằng `adopt.py --upgrade` —
  [`sync/DAILY-SYNC.md`](sync/DAILY-SYNC.md).

## Chỉ cần agent, skill và guard: cài dạng plugin

```bash
claude plugin marketplace add doxuta/ai-factory-kit
claude plugin install ai-factory-kit@ai-factory-kit
```

Từ phiên kế tiếp, ở mọi project: [4 agent](harness/agents/) và [5 skill](harness/skills/) với tiền tố
`ai-factory-kit:`, cùng [guard careful](harness/skills/careful/SKILL.md) trên mọi lệnh shell và mọi
lần sửa file. Giá: khoảng 1.040 token mỗi phiên, trước khi gọi gì
(`claude plugin details ai-factory-kit`).

Đây là harness chứ chưa phải cả xưởng. Chỉ bản cài đầy đủ ở trên mới có:

- **Gate và luồng Spec Kit.** Các agent và hai skill có nhắc `gates/run-chain.sh`, `specs/` và
  `/speckit-*`; project không có những thứ đó thì các dòng ấy không có gì để chạy.
- **Luật guard của riêng bạn.** `careful.json` của plugin là bản rỗng và mỗi lần cập nhật sẽ bị thay;
  `protected_branches` ngoài `main` và `master`, `extra_deny` và các khoá khác cần
  `adopt.py --register-guard`, nơi file đó là của bạn.
- **Link ra ngoài `harness/`.** 56 link tương đối trong 14 file trỏ tới `gates/`, `model/` và các thư
  mục tương tự mà bản cài không chép theo. Đọc những file đó trên GitHub.

Cài cả hai cũng được: guard chạy hai lần và câu trả lời chặt hơn thắng. Guard từ chối khi agent gọi
`claude plugin disable`, `uninstall` hay `marketplace remove` plugin này, hoặc sửa bản cài của nó, trong
giới hạn mà guard đã nói rõ (nó kiểm chuỗi lệnh, không phải sandbox); việc đó bạn làm ở terminal của mình.

## Bốn skill, cài bằng `npx skills add`

```bash
npx skills add doxuta/ai-factory-kit --skill caveman ponytail spec-first plan-and-tdd -a claude-code
```

Chép bốn file `SKILL.md` đó vào `.claude/skills/` và ghi một `skills-lock.json` bên cạnh
([skills CLI](https://github.com/vercel-labs/skills); không có `-a` thì nó cài cho mọi agent nó
dò thấy). Không có agent, không có hook, không có gate.

- **Không `careful`, không `--all`.** Guard là một hook; CLI này chỉ chép file, không đăng ký
  gì. Có `careful` thì matcher nằm ở `.claude/skills/careful/hooks/`, một bản không đăng ký và
  không bao giờ chạy (cái bẫy F10, xem [careful](harness/skills/careful/SKILL.md)), cạnh một
  skill mô tả một guard đang không bật. Lấy guard từ plugin ở trên hoặc từ
  `adopt.py --register-guard`.
- **Không bao giờ chạy trong project đã dựng bằng `adopt.py`.** Nó ghi đè các file skill mà
  `adopt.py` đã cài bằng bản gốc của repo, có link trỏ vào `gates/`, `model/`… thay vì
  `factory/`. Đo ngày 2026-11-10: `adopt.py --check` từ OK thành 19 lỗi (18 link chết và bản
  guard thứ hai). Nâng cấp các project đó bằng `adopt.py --upgrade`.
- **Link ra ngoài `harness/`** chết trong các bản chép, như với plugin. Đọc chúng trên GitHub.

## Bắt đầu nhanh — dành cho AI

Bạn là một AI agent được nối vào dự án dùng kit này. **Hãy đọc
[`AI-ONBOARDING.md`](AI-ONBOARDING.md) trước tiên** — file đó viết riêng cho bạn: thứ tự đọc,
những bất biến không bao giờ được phá, và cách mọi file trong kit liên kết với nhau.

## Dùng hằng ngày

Bảng tra cứu lệnh đầy đủ (mỗi lệnh `/speckit-*` sinh ra file gì, chạy vào lúc nào, agent và
skill nào tham gia ở bước đó) nằm trong [`model/SPEC-FLOW.md`](model/SPEC-FLOW.md) — tương đương
bảng lệnh của Spec Kit, nhưng gắn thêm vai trò và cổng kiểm quanh từng bước. Những việc không
phải feature — sửa bug, hotfix, refactor, spike, phát hành — có làn riêng trong
[`model/NON-FEATURE-WORK.md`](model/NON-FEATURE-WORK.md). "Xong" nghĩa là `./gates/run-chain.sh`
xanh. Kit có sẵn script cho ba khâu kiểm spec của chuỗi (doc-sync, spec-approval, spec-numbers)
và một bản tham chiếu cấu hình được cho khâu thứ tư (orphan-endpoints); còn format, static,
test, build và acceptance là lệnh của stack bạn chọn, và chúng đỏ — "not wired" — cho tới khi
feature 001 nối chúng vào ([GATES §1](gates/GATES.md)).

## Bên trong có gì

```
ai-factory-kit/
├── AI-ONBOARDING.md          ← cửa vào dành cho AI: thứ tự đọc + cách áp dụng kit
├── bin/                      ← adopt.py (cài · gộp · nâng cấp · tự kiểm) · kiểm link · số đo
├── constitution/             ← Tầng 0: khung hiến pháp (7 điều) + khung tầm nhìn (vision)
├── model/                    ← 3 tầng · dòng chảy spec · Phase 0 · archetype · làn khác · retro-fit
├── harness/                  ← khung .claude/: CLAUDE.md, rules, agents, skills, guard careful
├── gates/                    ← definition-of-done dạng script: bộ chạy chuỗi + cổng spec, đồng bộ
├── speckit/                  ← template ghi đè cho Spec Kit (spec, tasks), do adopt.py cài
├── sync/                     ← cách kit luôn được cập nhật, và cách dự án dùng kit theo kịp
├── examples/todo-api/        ← ví dụ: web app đa tổ chức, bộ xương đã nghiệm thu + một feature đang làm
├── examples/budget-cli/      ← ví dụ: CLI một người dùng, một feature nghiệm thu trọn vẹn
├── VERSION                   ← phiên bản kit
└── THIRD_PARTY_NOTICES.md    ← phần nào lấy từ dự án MIT nào, kèm thông báo bản quyền của họ
```

Mọi tài liệu trong `constitution/`, `model/`, `harness/`, `gates/`, `speckit/`, `sync/` và
`examples/` đều mở đầu bằng một comment khai **ai đọc nó và nó trỏ tới đâu** — đặt ngay sau
YAML frontmatter ở những file bắt buộc mở đầu bằng frontmatter (agent, rules, skill, spec,
template spec) — kit là một đồ thị có chủ đích, không phải một đống file. Link gãy được coi là bug: CI chạy `python3 bin/check-links.py .` ở mỗi
lần push.

## Nguồn gốc & giấy phép

Đúc kết từ nhà máy phần mềm Nexus (DOTB, 2026) — một engine metadata-driven đa tổ chức, xây
theo lối spec-first bằng AI dưới sự chỉ huy của con người. Kế thừa:
[github/spec-kit](https://github.com/github/spec-kit) (MIT — quy trình lệnh, và template spec,
tasks được điều chỉnh trong [`speckit/overrides/`](speckit/overrides/)) ·
[obra/superpowers](https://github.com/obra/superpowers) (MIT — spec-first, plan-and-tdd) ·
[juliusbrussee/caveman](https://github.com/juliusbrussee/caveman) (MIT — skill của họ) ·
[DietrichGebert/ponytail](https://github.com/DietrichGebert/ponytail) (MIT) ·
[garrytan/gstack](https://github.com/garrytan/gstack) (MIT — logic so khớp và thiết kế hai tầng
của guard `careful`) · định dạng skill [agentskills.io](https://agentskills.io). Thông báo bản
quyền và giấy phép của từng dự án, cùng chính xác phần nào lấy từ đâu:
[THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).

Giấy phép MIT — xem [LICENSE](LICENSE). Kit được cập nhật qua
[daily-ship sync](sync/DAILY-SYNC.md); lịch sử thay đổi: [CHANGELOG.md](CHANGELOG.md).
