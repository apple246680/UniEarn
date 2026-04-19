# UniEarn Flutter Demo — 實作規格（Single Source of Truth）

> **本文件在 `PROJECT_UNDERSTANDING.md` 之後建立，所有決策已確認。**
> **日期：** 2026-04-17
> **實作範圍：** 僅前端 Demo（Flutter，所有資料 in-memory mock）
> **規格依據：** Figma B（v2 Logo 配色）+ MVP-Scope.md（17 頁）+ 使用者確認決策
> **實作期間遇到的所有編碼決策 / 例外處理 / 模擬邏輯** 都要追加到本文件末尾的「§11 實作日誌」。

---

## 1. 技術棧

| 類別 | 選擇 | 說明 |
|------|------|------|
| Framework | Flutter | SDK `^3.11.4` |
| 語言 | Dart | |
| 狀態管理 | **Riverpod** (`flutter_riverpod`) | 決策 E.16 |
| 路由 | `go_router` | 支援 5 Tab shell + deep route |
| 字型 | `google_fonts` | 載入 Inter 全家族 |
| 圖示 | Flutter 內建 Material Design Icons（`Icons.*`） | 禁用 Emoji，任何 UI 文字 / 訊息 / placeholder 皆不得包含 Emoji |
| 日期 / 時間 | `intl` | 格式化絕對日期 `yyyy/MM/dd HH:mm:ss` |
| 圖片 | 內建 `Image.asset` | Logo 走 assets |
| Responsive | 自製 `Breakpoints` helper | mobile / tablet / desktop |
| Mock 資料 | 純 Dart class + 靜態 List | `lib/data/mock/` |
| 測試 | `flutter_test` | 單元 + Widget 測試 |
| Dark Mode | 不做 |

---

## 2. 目錄結構

```
lib/
├── main.dart
├── app.dart                              # ProviderScope + MaterialApp.router
├── theme/
│   ├── app_colors.dart                   # v2 色票常數 + ColorScheme
│   ├── app_typography.dart               # Inter TextTheme
│   ├── app_spacing.dart                  # 4/8/12/16/24/32/48/64
│   ├── app_radius.dart                   # 4/8/12/16/24/pill
│   ├── app_shadows.dart                  # Elevation 1-4
│   ├── app_theme.dart                    # ThemeData.light 組裝
│   └── breakpoints.dart                  # Responsive
├── router/
│   └── app_router.dart                   # go_router + ShellRoute
├── models/                               # 資料型別
│   ├── user.dart
│   ├── task.dart                         # + TaskStatus, TaskCategory
│   ├── transaction.dart                  # + TransactionType
│   ├── message.dart                      # + MessageType
│   ├── app_notification.dart             # + NotificationType
│   └── rating.dart
├── data/
│   └── mock/
│       ├── mock_users.dart
│       ├── mock_tasks.dart
│       ├── mock_messages.dart
│       ├── mock_transactions.dart
│       ├── mock_notifications.dart
│       └── mock_ratings.dart
├── providers/
│   ├── auth_provider.dart                # current user + login/logout
│   ├── tasks_provider.dart               # PENDING list + my published + my accepted
│   ├── wallet_provider.dart              # balance + transactions
│   ├── chats_provider.dart               # chat rooms + messages (Timer-based push)
│   ├── notifications_provider.dart       # Timer-based simulated push
│   └── ratings_provider.dart
├── features/
│   ├── splash/                           # P1
│   ├── auth/                             # P2 (4 步驟) + P3 (信箱驗證)
│   │   ├── login_page.dart
│   │   ├── register_step1_phone.dart
│   │   ├── register_step2_account.dart
│   │   ├── register_step3_email.dart
│   │   ├── register_step4_profile.dart
│   │   └── email_verify_page.dart
│   ├── home/                             # P4 任務大廳
│   ├── my_tasks/                         # P5
│   ├── chat/
│   │   ├── chat_list_page.dart           # P6
│   │   └── chat_room_page.dart           # P14
│   ├── wallet/                           # P7
│   ├── profile/
│   │   ├── profile_page.dart             # P8
│   │   ├── edit_profile_page.dart        # P16
│   │   └── settings_page.dart            # P17
│   ├── task_create/                      # P9
│   ├── task_detail/                      # P10 (獵人視角)
│   ├── task_in_progress/                 # P11 (發單者視角)
│   ├── verify_code/                      # P12
│   ├── rating/                           # P13
│   └── notifications/                    # P15
└── widgets/                              # 共用元件
    ├── ue_scaffold.dart                  # 含 Top Nav + Bottom Nav
    ├── ue_bottom_nav.dart
    ├── ue_top_nav.dart
    ├── uc_badge.dart                     # 右上角錢包 badge
    ├── task_card.dart                    # 摘要模式 + 展開模式
    ├── category_chip.dart
    ├── task_status_badge.dart
    ├── primary_button.dart               # 主要 CTA
    ├── secondary_button.dart
    ├── ue_text_field.dart
    ├── ue_modal.dart
    ├── empty_state.dart
    ├── star_rating.dart
    ├── code_input.dart                   # 4 格暗號輸入
    ├── step_indicator.dart               # 註冊 4 步進度條
    └── responsive_builder.dart

assets/
├── logo/
│   └── logo_transparent.png              # Logo透明.png 複製進來
└── fonts/                                # （若改離線載字型）

test/
└── ...（對應 widgets / models 的單元測試）
```

---

## 3. Theme Tokens

### 3.1 Colors（`theme/app_colors.dart`）

```dart
class AppColors {
  // Primary (青綠色，來自 Logo 學士帽)
  static const primary900 = Color(0xFF072A33);
  static const primary800 = Color(0xFF0A3D4A);
  static const primary700 = Color(0xFF0D4F5F); // ★ Base 品牌主色
  static const primary600 = Color(0xFF11697D);
  static const primary500 = Color(0xFF168396);
  static const primary400 = Color(0xFF1FA3B8);
  static const primary300 = Color(0xFF4DBDD0);

  // Accent (亮綠/青，來自 Logo U 字)
  static const accent800 = Color(0xFF2E8A8A);
  static const accent700 = Color(0xFF3EA8A8);
  static const accent600 = Color(0xFF50BABA);
  static const accent500 = Color(0xFF6ECECE); // ★ Base 強調色
  static const accent400 = Color(0xFF8EDADA);
  static const accent300 = Color(0xFFB0E7E7);
  static const accent200 = Color(0xFFD4F3F3);

  // Neutral
  static const neutral900 = Color(0xFF1A1A2E);
  static const neutral700 = Color(0xFF374151);
  static const neutral500 = Color(0xFF6B7280);
  static const neutral400 = Color(0xFF9CA3AF);
  static const neutral300 = Color(0xFFD1D5DB);
  static const neutral100 = Color(0xFFF3F4F6);
  static const white     = Color(0xFFFFFFFF);

  // Semantic
  static const success = Color(0xFF10B981);
  static const warning = Color(0xFFF59E0B);
  static const error   = Color(0xFFEF4444);
  static const info    = Color(0xFF3B82F6);

  // 語意別名
  static const brand       = primary700;       // 主品牌
  static const cta         = accent600;        // 主要 CTA（接單、發布、確認）用較亮的 Accent
  static const bg          = white;            // 頁面主背景
  static const surface     = neutral100;       // 次背景 / 卡片底
  static const textPrimary = neutral900;
  static const textMuted   = neutral500;
  static const border      = neutral300;
  static const borderFocus = primary700;
}
```

> **CTA 色決定：** Figma B 沒有明確的 Green CTA（Style-A 的 `#22C55E`）。改用 **Accent 600 `#50BABA`** 作為主要動作按鈕，與青綠品牌一致。成功狀態仍用 Semantic `Success #10B981`（打勾、完成）。

### 3.2 Typography（`theme/app_typography.dart`）

全站用 `GoogleFonts.inter()`。

| Token | Size | Weight | 用途 |
|-------|------|--------|------|
| displayLarge | 48 | w800 | Hero 頁大標 |
| headlineLarge | 32 | w700 | 區塊大標（任務大廳）|
| headlineMedium | 24 | w600 | 卡片標題、金額大字 |
| titleLarge | 20 | w600 | 副標 |
| titleMedium | 18 | w600 | 次要標題 |
| bodyLarge | 18 | w400 | 長文 |
| bodyMedium | 16 | w400 | **預設內文** |
| bodySmall | 14 | w400 | 輔助文字 |
| labelLarge | 14 | w600 | 按鈕文字 |
| labelMedium | 12 | w500 | Badge、分類標 |
| labelSmall | 10 | w600 | Caption、Bottom Nav |

```dart
TextTheme appTextTheme = GoogleFonts.interTextTheme(const TextTheme()).copyWith(...);
```

### 3.3 分類配色（`models/task.dart` 中 enum 的擴充）

| 分類 | Material Icon | 背景色 | 文字 |
|------|---------------|--------|------|
| 代買跑腿 `errand` | `Icons.local_cafe` | `primary700` | `white` |
| 課業輔導 `tutoring` | `Icons.menu_book` | `info #3B82F6` | `white` |
| 生活互助 `lifehack` | `Icons.build` | `warning #F59E0B` | `neutral900` |
| 其他 `other` | `Icons.more_horiz` | `neutral500` | `white` |

### 3.4 Spacing（`theme/app_spacing.dart`）

```dart
class Sp {
  static const s1  = 4.0;
  static const s2  = 8.0;
  static const s3  = 12.0;
  static const s4  = 16.0; // 預設 padding
  static const s6  = 24.0;
  static const s8  = 32.0;
  static const s12 = 48.0;
  static const s16 = 64.0;
}
```

### 3.5 Border Radius（`theme/app_radius.dart`）

```dart
class Rad {
  static const r4  = 4.0;
  static const r8  = 8.0;
  static const r12 = 12.0; // 預設
  static const r16 = 16.0; // 卡片
  static const r24 = 24.0; // 大卡片
  static const pill = 9999.0;
}
```

### 3.6 Shadows / Elevation（`theme/app_shadows.dart`）

Figma B 柔和陰影（具體 offset/blur 對照 Material Elevation）：

```dart
class Elev {
  // Elevation 1 — 卡片
  static final e1 = [
    BoxShadow(color: Color(0x0F000000), offset: Offset(0, 1), blurRadius: 2),
    BoxShadow(color: Color(0x0F000000), offset: Offset(0, 2), blurRadius: 4),
  ];
  // Elevation 2 — Dropdown
  static final e2 = [
    BoxShadow(color: Color(0x14000000), offset: Offset(0, 4), blurRadius: 8),
    BoxShadow(color: Color(0x0F000000), offset: Offset(0, 2), blurRadius: 4),
  ];
  // Elevation 3 — Modal
  static final e3 = [
    BoxShadow(color: Color(0x1F000000), offset: Offset(0, 10), blurRadius: 20),
    BoxShadow(color: Color(0x14000000), offset: Offset(0, 4), blurRadius: 8),
  ];
  // Elevation 4 — Toast / Popover
  static final e4 = [
    BoxShadow(color: Color(0x29000000), offset: Offset(0, 20), blurRadius: 40),
    BoxShadow(color: Color(0x1F000000), offset: Offset(0, 10), blurRadius: 20),
  ];
}
```

### 3.7 Breakpoints（`theme/breakpoints.dart`）

| 名稱 | 區間 | 用途 |
|------|------|------|
| mobile | `< 600` | 主設計基準（390px） |
| tablet | `600 – 1024` | 2 欄布局（任務列表、聊天雙欄） |
| desktop | `> 1024` | 3 欄布局（側欄 + 主內容 + 詳情預覽） |

```dart
class Bp {
  static const mobile = 600.0;
  static const tablet = 1024.0;

  static bool isMobile(BuildContext c)  => MediaQuery.sizeOf(c).width <  mobile;
  static bool isTablet(BuildContext c)  => MediaQuery.sizeOf(c).width >= mobile && MediaQuery.sizeOf(c).width < tablet;
  static bool isDesktop(BuildContext c) => MediaQuery.sizeOf(c).width >= tablet;
}
```

Bottom Navigation 在 mobile 顯示；tablet/desktop 改成左側 `NavigationRail`。

---

## 4. pubspec.yaml 依賴

```yaml
dependencies:
  flutter:
    sdk: flutter
  flutter_riverpod: ^2.5.0
  go_router: ^14.2.0
  google_fonts: ^6.2.0
  intl: ^0.19.0
  cupertino_icons: ^1.0.8

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^6.0.0

flutter:
  uses-material-design: true
  assets:
    - assets/logo/
  # fonts 由 google_fonts 線上載入，不需要在這宣告
```

---

## 5. Mock Data 設計

### 5.1 預設用戶
- 目前登入用戶 = `me`（暱稱「小明」，學校：某某大學，餘額 420 UC，評分 4.8）
- 其他 10–15 個 mock 用戶（提供發單 / 接單情境）

### 5.2 預設任務（至少 10 筆）
- 混合四個分類
- 混合四種狀態（PENDING 最多、IN_PROGRESS 有 1–2 筆、COMPLETED 有 2–3 筆、CANCELLED 1 筆）
- 其中 1 筆為目前用戶發布、1 筆為目前用戶接單（用於 P5 我的任務展示）

### 5.3 預設訊息
- 每個 IN_PROGRESS / COMPLETED 任務都有一組對話
- 至少 1 個對話有未讀訊息（用於 P6 badge）

### 5.4 預設通知
- 5–8 筆混合類型
- 至少 2 筆未讀

---

## 6. 即時模擬機制

| 位置 | 機制 |
|------|------|
| 聊天即時刷新 | `Timer.periodic(Duration(seconds: 8))` 在某對話中插入一則對方訊息（mock）|
| 通知定時推送 | `Timer.periodic(Duration(seconds: 30))` 隨機新增 1 筆通知 |
| 接單成功反悔 | 5 秒 Undo Toast（`SnackBar` with action）|
| 註冊 SMS / Email 驗證 | **純 UI**，任意 6 碼輸入都當通過 |

所有 Timer 在 `ConsumerWidget.dispose` / `Notifier.dispose` 時清理。

---

## 7. 路由設計（go_router）

```
/splash                         # P1
/login                          # P2 登入
/register/phone                 # P2 step 1
/register/account               # P2 step 2
/register/email                 # P2 step 3
/register/profile               # P2 step 4
/verify-email                   # P3

ShellRoute (5 Tab)
  /home                         # P4
  /my-tasks                     # P5
  /chats                        # P6
  /wallet                       # P7
  /profile                      # P8

/tasks/new                      # P9
/tasks/:id                      # P10 或 P11（依當前用戶角色）
/tasks/:id/verify               # P12
/tasks/:id/rate                 # P13

/chats/:taskId                  # P14
/notifications                  # P15

/profile/edit                   # P16
/settings                       # P17
```

---

## 8. 實作順序（里程碑）

### M1 — 骨架（先確保整個專案跑得起來）
1. `pubspec.yaml` 加依賴
2. Theme tokens（app_colors / app_typography / app_spacing / app_radius / app_shadows / breakpoints / app_theme）
3. Logo 資產搬進 `assets/logo/logo_transparent.png`
4. `app.dart` + `main.dart`（`ProviderScope` + `MaterialApp.router` + Inter）
5. `app_router.dart` 骨架（所有路由先接 placeholder）
6. 共用元件：`UcBadge`、`PrimaryButton`、`SecondaryButton`、`UeTextField`、`CategoryChip`、`TaskCard`（摘要）、`TaskStatusBadge`、`StarRating`、`CodeInput`、`StepIndicator`、`EmptyState`、`UeBottomNav`、`UeTopNav`、`ResponsiveBuilder`
7. Mock models + mock data

### M2 — 核心交易流程（最能 demo 產品價值）
8. P4 首頁（Hero + 分類橫滑 + 任務列表 + FAB）
9. P9 發布任務（表單 + 餘額檢查 + 確認 Modal）
10. P10 任務詳情（獵人視角：一鍵接單 + 詢問）
11. P11 任務進行中（發單者視角：4 碼暗號顯示）
12. P12 暗號驗證（4 格輸入 + 成功/失敗/鎖定三態）
13. P13 雙盲評價

### M3 — 錢包與我的任務
14. P7 錢包（餘額卡 + 絕對日期交易紀錄）
15. P5 我的任務（Tab + 狀態篩選）

### M4 — 聊天與通知
16. P6 聊天列表
17. P14 聊天對話（圖片 placeholder + Timer 模擬對方回訊）
18. P15 通知中心（Timer 定時推送）

### M5 — 個人中心
19. P8 個人中心
20. P16 編輯個人資訊
21. P17 設定

### M6 — Auth Flow（Demo 可提供「跳過登入」入口但仍完整實作）
22. P1 Splash
23. P2 登入頁
24. P2 註冊 4 步驟
25. P3 信箱驗證

### M7 — 打磨
26. Responsive 驗證（mobile / tablet / desktop）
27. 空狀態、錯誤狀態、Loading 狀態覆蓋
28. 基本動效（頁面切換、按鈕 ripple）
29. 基本 Widget 測試覆蓋關鍵元件

---

## 9. 品質基線

- [ ] `flutter analyze` 0 warnings
- [ ] 所有頁面都可從對應入口進入
- [ ] 核心交易流程（P9 → P10 → P11 → P12 → P13）可端到端點一遍
- [ ] 每個 Tab 下有基本空狀態畫面
- [ ] Mobile 390px / Tablet 768px / Desktop 1440px 三個寬度都可用
- [ ] 所有圖示採 Material Design Icons（`Icons.*`），全站沒有 Emoji（含 Dart 字串、SnackBar、Toast、AlertDialog、錯誤訊息、空狀態文案）
- [ ] Logo 用 `logo_transparent.png`

---

## 10. 後端職責邊界（Demo 不實作，僅在模型層保留欄位）

依使用者回覆「有些事後端的」，以下邏輯**只 mock 前端展示**，不處理真實安全/驗證：

| 規則 | Demo 行為 |
|------|----------|
| `.edu.tw` 信箱真實性 | 純字串檢查 `endsWith('.edu.tw')`，不查 DNS/MX |
| SMS 驗證碼發送 | 純 UI，任意 6 碼算通過 |
| 用戶名唯一性檢查 | 檢查本地 mock 清單是否重複 |
| UC 餘額並發扣款 | 單機 setState，不處理 race condition |
| 任務樂觀鎖（多人接單） | 本機 state，第一次接單成功即鎖定 |
| 暗號隨機產生 | 前端 `Random()` 產 4 位數字 |
| 雙盲評價 | 本機 state，另一方的評分直接用 mock 資料揭曉 |
| 推播通知 | Timer 在 App 內模擬，不連 FCM/APNs |
| 金流審計 | Transaction 清單是純展示 |
| 防作弊 / 黑名單 | 不做 |

---

## 11. 實作日誌（實作過程持續追加）

_實作期間遇到的決策、繞過方案、Figma 和規格衝突的處理，全部記錄在這裡。_

| 日期 | 主題 | 內容 |
|------|------|------|
| 2026-04-17 | 規格確認 | 所有 18 項決策由使用者確認完畢，開工依據就緒 |
| 2026-04-17 | CTA 色源 | Figma B 無明確 CTA 綠，改採 Accent 600 `#50BABA` 做主要 CTA；成功狀態仍用 Semantic `#10B981`（打勾等） |
| 2026-04-17 | 分類配色 | Figma B 未定義分類色，自訂為 Primary 700 / Info / Warning / Neutral 500，於 §3.3 |
| 2026-04-17 | 禁用 Emoji | 全站所有文件、程式碼、UI 文字、訊息、placeholder 都禁用 Emoji；既有文件已移除 |
| 2026-04-17 | 日期格式 | 交易紀錄 / 通知時間 / 任何時間顯示統一使用 `yyyy/MM/dd HH:mm:ss`（含秒） |
| 2026-04-17 | 圖示系統 | 原規劃 Lucide Icons 改為 Flutter 內建 Material Design Icons（`Icons.*`）；移除 `lucide_icons` 依賴，保持零第三方圖示庫 |
| 2026-04-18 | 全頁實作 | M2–M6 全部 17 頁從 EmptyState 占位升級為完整實作；P4 首頁加上分類篩選列；P9 表單含餘額檢查、急件開關、時間選擇；P10 任務詳情含角色感知 CTA（獵人接單/發單者查看進度/已接單者驗證）；P11 加上可複製的 4 碼暗號卡；P12 含 5 次鎖定態；P13 實作雙盲評價（自評 → 等待 → 揭曉）；P7 錢包用漸層卡＋分日群組交易；P5 雙 Tab + 狀態篩選；P6/P14 聊天列表與對話；P15 通知中心按型別跳轉；P8/P16/P17 個人中心、編輯、設定；P2 登入 + 四步註冊（含 SMS/EMAIL 模擬 60 秒重送）；P3 信箱驗證獨立頁。 |
| 2026-04-18 | 接單 5 秒反悔 | 採 SnackBar + `SnackBarAction('反悔')` 實作，不另外做 Timer-based undo；Undo 透過 `tasksProvider.cancelTask` 同一 API 回退 |
| 2026-04-18 | 暗號驗證鎖定 | 達 5 次失敗後進入頁面級 `locked` 狀態（紅色卡片），提示聯繫發單者；provider 仍只做比對，無後端鎖定邏輯 |
| 2026-04-18 | 雙盲評價揭曉 | 以 `ratingsProvider.notifier.from()` 同時查詢雙方是否均已評分；兩方皆存在時才顯示對方評價 |
| 2026-04-18 | 聊天任務結束態 | 任務 status 為 `completed` 或 `cancelled` 時，ChatRoom 以系統訊息「任務已結束」呈現並停用輸入框 |
| 2026-04-18 | Dropdown API | 全面改用 Flutter 3.22+ 的 `initialValue` 而非已 deprecated 的 `value` 參數 |
| 2026-04-18 | Switch activeColor | 採用 `activeThumbColor`（Flutter 3.31+）取代已 deprecated 的 `activeColor` |

