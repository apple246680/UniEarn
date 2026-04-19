# UniEarn 專案理解總整理

> **文件用途：** 在開始 Flutter 前端 Demo 實作前，先對齊雙方對專案的理解
> **建立日期：** 2026-04-17
> **實作範圍：** 僅前端 Demo（Flutter，不含後端）
> **整理依據：** 企劃書 PDF + PRD.md + MVP-Scope.md + Style-A-StyleGuide.md + Style-C-StyleGuide.md + 4 個 HTML Demo + Figma A + Figma B（v2 Logo 配色）

---

## 一、產品本質（一句話）

**UniEarn（優利賺）** — 校園微型勞務媒合 App，大學生在手機上「極速發單／一鍵接單」，用平台代幣 **UniCoin (UC)** 託管支付，面交後靠 **4 碼暗號** 驗證完成，再雙盲互評建立信用履歷。

核心記憶點：
- 順路經濟（女二舍下樓買滷味、幫忙搬包裹、幫拿印表本）
- 30 秒發單、一鍵接單、口頭暗號、雙盲評價
- UC 只在平台內流通（MVP 不兌法幣、不充值）

---

## 二、使用者與角色

| 角色 | 說明 |
|------|------|
| 發單者 Publisher | 發任務、付 UC；多為大二~大四、宿舍較遠 |
| 接單者 / 獵人 Hunter | 接任務、賺 UC；多為大一~大二、時間彈性 |

同一用戶可同時擁有兩個角色（發單 / 接單切換）。

---

## 三、核心交易流程（4 階段）

```
階段1 發單與託管 → 階段2 接單與鎖定 → 階段3 面交與暗號 → 階段4 撥款與雙盲評價
```

1. **發單與託管** Publisher 填任務 → 系統從錢包扣 UC 到託管帳戶 → 任務狀態 `PENDING`
2. **接單與鎖定** Hunter 一鍵接單（樂觀鎖，僅一人成功）→ 狀態 `IN_PROGRESS` → 系統生 4 碼暗號（只有 Publisher 看得到）
3. **面交與暗號** 雙方實體面交，Publisher **口頭**告知 4 碼（禁止用聊天傳）
4. **撥款與雙盲評價** Hunter 在 App 輸入暗號 → 驗證成功 → 託管 UC 撥給 Hunter → 狀態 `COMPLETED` → 雙方互評 1–5 星（雙盲，等兩邊都評才揭曉）

錯誤輸入暗號連續 5 次 → 鎖定，需聯繫發單者/客服。

---

## 四、MVP 頁面清單（17 頁）

### Auth Flow（3 頁）
| # | ID | 說明 |
|---|----|----|
| P1 | splash | Logo 動畫 → 判斷登入狀態 |
| P2 | auth | 4 步註冊（手機 → 帳號 → 學校信箱 → 基本資料）/ 登入（用戶名/手機/信箱 + 密碼） |
| P3 | email-verify | `.edu.tw` 信箱驗證 |

### 5 大 Tab 主頁
| # | ID | Tab | 說明 |
|---|----|-----|-----|
| P4 | home | 首頁 | Hero 問候 + 分類橫滑 + 任務列表 + FAB |
| P5 | my-tasks | 任務 | 我發布 / 我接的 切換 + 狀態篩選 |
| P6 | chat-list | 聊天 | 按任務分組的對話列表 |
| P7 | wallet | 錢包 | UC 餘額 + 交易紀錄 |
| P8 | profile | 我的 | 個人資訊 + 評分 + 設定入口 |

### 任務核心流程（5 頁）
| # | ID | 說明 |
|---|----|----|
| P9 | create-task | 發布任務（表單 + 餘額檢查 + 二次確認） |
| P10 | task-detail | 任務詳情（獵人視角：一鍵接單 / 詢問） |
| P11 | task-in-progress | 任務進行中（發單者視角：顯示 4 碼暗號） |
| P12 | verify-code | 暗號驗證（獵人視角：4 格輸入 + 成功/失敗/鎖定） |
| P13 | rating | 雙盲評價（1–5 星 + 快速標籤 + 文字） |

### 輔助頁（4 頁）
| # | ID | 說明 |
|---|----|----|
| P14 | chat-room | 對話（文字 + 圖片，綁定任務；系統自動偵測 4 碼暗號） |
| P15 | notifications | 通知中心（接單/完成/評價/聊天/取消/系統） |
| P16 | edit-profile | 個人資訊編輯 |
| P17 | settings | 設定（改密碼、通知開關、登出、關於） |

底部導航（5 Tab）：`首頁 / 任務 / 聊天 / 錢包 / 我的`

---

## 五、資料模型（前端狀態需要的 shape）

### User
```
id, username(登入用,唯一), display_name(顯示名),
real_name?, phone, email(.edu.tw), avatar_url?,
university, department?, grade?, bio?, gender?,
wallet_balance(預設50), rating, phone_verified, email_verified
```

### Task
```
id, publisher_id, hunter_id?,
title, category(代買跑腿/課業輔導/生活互助/其他),
location, deadline?, description?, reward(UC, 最低10),
status(PENDING|IN_PROGRESS|COMPLETED|CANCELLED),
verification_code(4碼, 僅 publisher 可見),
created_at
```

### Transaction
```
id, task_id, from_user_id, to_user_id?, amount,
type(WELCOME_BONUS|ESCROW_LOCK|PAYOUT|REFUND)
```

### Message（聊天）
```
id, task_id, sender_id, receiver_id,
content, type(TEXT|IMAGE|SYSTEM), image_url?, created_at
```

### Notification
```
id, user_id, type(TASK_ACCEPTED|TASK_COMPLETED|RATING|CHAT|CANCELLED|SYSTEM),
title, body, task_id?, is_read, created_at
```

### Rating（雙盲）
```
id, task_id, from_user_id, to_user_id,
score(1-5), comment?, tags[], created_at
```

Demo 階段可全部用 in-memory mock data（List + ValueNotifier / Provider / Riverpod）。

---

## 六、設計風格決策（重點）

### 目前有兩套並存的設計：

#### Style-A「校園活力派」（Figma A）
- 紫色系：Primary `#7C3AED`、Text `#4C1D95`、CTA Green `#22C55E`
- 黃 `#FDE047`、粉 `#FBCFE8` 做分類配色
- 粗邊框 `2px solid #4C1D95` + Block Shadow `4px 4px 0`
- 字型：Space Grotesk（標題）+ DM Sans（內文）
- 原 Style-A 使用 Lucide Icons（本專案實作改用 Material Design Icons，全站不用 Emoji）
- 「大膽、年輕、手繪感」

#### MVP v2「Logo 配色版」（Figma B）← **使用者指定以此為主**
改用 Logo 原本的 **青綠色系**：

| 類別 | 名稱 | HEX | 備註 |
|------|------|-----|------|
| Primary 900 | | `#072a33` | 最深青 |
| Primary 800 | | `#0a3d4a` | |
| **Primary 700 ★** | Base | `#0d4f5f` | **品牌主色（學士帽色）** |
| Primary 600 | | `#11697d` | |
| Primary 500 | | `#168396` | |
| Primary 400 | | `#1fa3b8` | |
| Primary 300 | | `#4dbdd0` | |
| Accent 800 | | `#2e8a8a` | |
| Accent 700 | | `#3ea8a8` | |
| Accent 600 | | `#50baba` | |
| **Accent 500 ★** | Base | `#6ecece` | **強調色（U 字亮綠/青）** |
| Accent 400 | | `#8edada` | |
| Accent 300 | | `#b0e7e7` | |
| Accent 200 | | `#d4f3f3` | |
| Neutral 900 | | `#1a1a2e` | 主要文字 |
| Neutral 700 | | `#374151` | |
| Neutral 500 | | `#6b7280` | 輔助文字 |
| Neutral 400 | | `#9ca3af` | |
| Neutral 300 | | `#d1d5db` | 邊框 |
| Neutral 100 | | `#f3f4f6` | 次背景 |
| White | | `#ffffff` | 主背景 |
| Success | | `#10b981` | 成功/已完成 |
| Warning | | `#f59e0b` | 警告/急件 |
| Error | | `#ef4444` | 錯誤/取消 |
| Info | | `#3b82f6` | 資訊 |

**Typography（Inter 單一字型家族）:**
| Token | Size / Weight |
|-------|--------------|
| H1 / Display | 48px Extra Bold |
| H2 / Section | 32px Bold |
| H3 / Card | 24px Semi Bold |
| H4 / Subtitle | 20px Semi Bold |
| Body Large | 18px Regular |
| Body Default | 16px Regular |
| Body Small | 14px Regular |
| Caption | 12px Medium |

**Spacing（4px base grid）:** 4 / 8 / 12 / 16 / 24 / 32 / 48 / 64
**Border Radius:** 4 / 8 / 12（預設）/ 16 / 24 / Full Pill
**Shadows:** Elevation 1（卡片）/ 2（下拉）/ 3（Modal）/ 4（Toast）— 用柔和陰影，不是 Style-A 的 Block Shadow

### 實作方向（給使用者確認）

v2 是把 Style-A 的紫色整個換成 Logo 青綠色 + 改用 Inter 單一字型 + 改用柔和陰影（而不是 Block Shadow）。  
等於 **視覺基調從「活力派對」變成「清爽專業的校園色」**，更符合 Logo 個性。

以下需要你確認：

- [ ] **設計元素是否完全照 v2？** 我的讀法：色彩 + 字型 + 陰影照 Figma B；頁面版面配置（5 Tab、任務卡片層次、FAB 位置、暗號大字顯示…）仍依 MVP-Scope.md 的 17 頁規格走。因為 Figma B 只提供 Design System 頁、沒有實際 17 頁畫面 mockup。
- [ ] **Block Shadow vs 柔和陰影：** Figma B 用 Elevation 1–4（柔和）；我會用柔和陰影，放棄 Style-A 的 `4px 4px 0 #4C1D95` block shadow。
- [ ] **圓角尺寸：** 預設用 v2 的 `12px`，卡片 `16px`，按鈕 `8–12px`，chip `Full Pill`。
- [ ] **字型：** Flutter 用 `google_fonts` 套件載 `Inter`。全站單一字型。（Style-A 原本的 Space Grotesk + DM Sans 不用）
- [ ] **分類配色：** Style-A 用紫/黃/粉區分四大分類。v2 要用什麼？建議：代買跑腿 Primary 700、課業輔導 Info、生活互助 Warning、其他 Neutral 500。或者四個分類都用 Primary 但深淺不同。
- [ ] **卡片範例的金額單位：** Figma B 卡片上寫 `NT$800 / NT$150 / NT$1200`；但 PRD 全程用 `UC`。Demo 我會**統一用 `UC`**，和 PRD 一致，Figma 裡的 NT$ 當成設計稿示意。

---

## 七、Flutter Demo 實作規劃（草案）

### 技術選型
- Flutter（SDK ^3.11.4，pubspec 已設定）
- 狀態管理：建議 **Riverpod** 或 **Provider**（Demo 不需要 BLoC 的複雜度）
- 路由：`go_router`（支援 5 Tab + deep route）
- 字型：`google_fonts` 載 Inter
- Icon：Flutter 內建 Material Design Icons（`Icons.*`），全站禁用 Emoji
- Mock data：純 Dart class + 靜態 List，放 `lib/data/mock/`
- 國際化：MVP 先中文 hardcode，之後再抽 `intl`

### 目錄結構提案
```
lib/
├── main.dart
├── app.dart                    # MaterialApp + theme + router
├── theme/
│   ├── colors.dart             # v2 色票
│   ├── typography.dart         # Inter 字級
│   ├── spacing.dart            # 4/8/12/16/24/32/48/64
│   └── theme.dart              # ThemeData 組裝
├── router/
│   └── app_router.dart         # go_router 設定
├── models/
│   ├── user.dart
│   ├── task.dart
│   ├── transaction.dart
│   ├── message.dart
│   ├── notification.dart
│   └── rating.dart
├── data/
│   └── mock/                   # 假資料
│       ├── mock_users.dart
│       ├── mock_tasks.dart
│       └── ...
├── providers/                  # Riverpod notifiers
│   ├── auth_provider.dart
│   ├── task_provider.dart
│   ├── wallet_provider.dart
│   └── ...
├── features/
│   ├── auth/                   # P1-P3
│   ├── home/                   # P4
│   ├── my_tasks/               # P5
│   ├── chat/                   # P6, P14
│   ├── wallet/                 # P7
│   ├── profile/                # P8, P16, P17
│   ├── task_create/            # P9
│   ├── task_detail/            # P10
│   ├── task_progress/          # P11
│   ├── verify_code/            # P12
│   ├── rating/                 # P13
│   └── notifications/          # P15
└── widgets/                    # 共用元件
    ├── task_card.dart
    ├── category_chip.dart
    ├── uc_badge.dart
    ├── block_button.dart
    ├── bottom_nav.dart
    └── ...
```

### 建議實作順序
1. **Theme + 共用元件**（colors / typography / TaskCard / UcBadge / BottomNav）
2. **骨架路由 + 5 Tab 殼**（P4/P5/P6/P7/P8，每頁先放 placeholder）
3. **首頁完整版** P4（Hero + 分類 + 任務列表 + FAB）
4. **任務核心流程** P9 → P10 → P11 → P12 → P13（最重要、最能展示產品價值）
5. **錢包** P7（餘額卡 + 交易時間線）
6. **我的任務** P5
7. **聊天** P6 + P14
8. **個人中心** P8 + P16 + P17
9. **通知** P15
10. **註冊/登入** P1-P3（Demo 可先跳過或最後做）

### Demo 目標
- 所有 17 頁可以走得通（靜態 + 假資料可互動）
- 核心交易流程（發單 → 接單 → 暗號 → 評價）可以端對端點一遍
- 不需要真的後端/網路/推播；所有狀態都 in-memory

---

## 八、決策清單（已於 2026-04-17 確認）

### A. 視覺
1. **v2 青綠色系全用**，Style-A 紫色完全不保留
2. 分類配色採 v2 色票（詳見 `IMPLEMENTATION_SPEC.md` §3.3）
3. 字型：**Inter 單一家族**
4. 陰影：**Figma B 柔和 Elevation**，不用 Block Shadow
5. Logo：**`Logo透明.png`**（透明版）

### B. 金額與 UC
6. 全站統一 `UC`
7. 初始 50 UC、最低懸賞 10 UC（部分規則屬後端職責，Demo 僅 mock 前端邏輯）
8. 交易紀錄顯示：**絕對日期**，格式 `yyyy/MM/dd HH:mm:ss`（例：`2026/04/17 14:32:05`）

### C. 流程簡化
9. 註冊 **4 步驟全做**
10. SMS / 學校信箱驗證**只做 UI**（輸入任意 6 碼都算通過）
11. 聊天：**即時刷新**（Timer 模擬推送）
12. 通知中心：**模擬系統定時推新通知**

### D. 範圍
13. Dark Mode 不做
14. 非 MVP 功能（OAuth、動態加價、黑名單、充值、Level/成就）全延後
15. 17 頁全部 UI 可點，細節互動 placeholder 即可

### E. 技術
16. 狀態管理：**Riverpod**
17. **Responsive 要做**（mobile 390px / tablet / desktop breakpoints）
18. Flutter SDK `^3.11.4`

---

## 九、產出物（目前狀態）

| 檔案 | 狀態 |
|------|------|
| 企劃書（草圖版）.pdf | 已讀（5 頁，商業策略 + 問題 + 市場 + 產品骨架）|
| UIUX/PRD.md | 已讀（MVP 產品規格 + 資料庫草稿 + Mermaid 流程圖）|
| UIUX/MVP-Scope.md | 已讀（17 頁規格最完整版本）|
| UIUX/Style-A-StyleGuide.md | 已讀（紫色系 Block UI）|
| UIUX/Style-C-StyleGuide.md | 已讀（極簡信任派，備選方案）|
| UIUX/demos/*.html | 已讀（4 套樣式互動原型）|
| Logo 圖檔 | 已看（透明 PNG + 2 個 JPG，藍綠配色學士帽 + U 字）|
| Figma A（Style-A 紫色）| 已取得 Design System 元素（Metadata）|
| Figma B（v2 青綠色）| 已取得完整 Design System 元素（**主要依據**）|
| FlutterProject/UniEarn | 已檢查（空白 boilerplate，lib/main.dart 只有殼）|

---

## 十、下一步（已可開工）

決策全部確認，實作規格已另寫於 **[`IMPLEMENTATION_SPEC.md`](./IMPLEMENTATION_SPEC.md)**，包含：

- 精確 theme tokens（Color / Typography / Spacing / Radius / Shadow / Elevation）
- 目錄結構 + `pubspec.yaml` 依賴
- Riverpod provider 架構
- Mock data schema
- Responsive breakpoints
- 17 頁實作任務清單與順序

> **實作過程同步記錄：** 所有編碼決策、例外處理、模擬邏輯會持續追加至 `IMPLEMENTATION_SPEC.md`，避免資訊散落。
