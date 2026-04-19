# UniEarn（優利賺）

校園微型勞務媒合 App — 大學生用 **UniCoin (UC)** 託管支付，面交後以 **4 碼暗號** 驗證完成，再以雙盲互評建立信用履歷。

> **目前狀態：** Flutter 前端 Demo（純 in-memory / Hive mock，無後端）。規格以 `docs/PROJECT_UNDERSTANDING.md` 與 `docs/IMPLEMENTATION_SPEC.md` 為準。

---

## 一、核心流程

```
階段1 發單與託管 → 階段2 接單與鎖定 → 階段3 面交與暗號 → 階段4 撥款與雙盲評價
```

1. **發單與託管** — Publisher 從錢包扣 UC 到託管帳戶，任務狀態 `PENDING`
2. **接單與鎖定** — Hunter 一鍵接單（樂觀鎖），狀態 `IN_PROGRESS`，系統產生 4 碼暗號（僅 Publisher 可見）
3. **面交與暗號** — 雙方實體面交，Publisher 口頭告知暗號（可用 QR 掃描替代輸入）
4. **撥款與雙盲評價** — Hunter 輸入暗號驗證成功 → 託管 UC 撥給 Hunter → 狀態 `COMPLETED`

暗號連續錯 5 次 → 鎖定，需聯繫發單者 / 客服。

---

## 二、技術棧

| 類別 | 工具 |
|------|------|
| Framework | Flutter SDK `^3.11.4` |
| 狀態管理 | `flutter_riverpod` ^2.5.1 |
| 路由 | `go_router` ^14.2.7 |
| 字型 | `google_fonts` ^6.2.1（Inter 單一家族） |
| 圖示 | Flutter 內建 Material Design Icons |
| 日期 | `intl` ^0.19.0（格式 `yyyy/MM/dd HH:mm:ss`） |
| 本地儲存 | `hive` ^2.2.3 + `hive_flutter` |
| 圖片 | `image_picker` ^1.1.2 |
| QR Code | `qr_flutter` ^4.1.0（產生）+ `mobile_scanner` ^5.2.3（掃描） |
| 圖表 | `fl_chart` ^0.69.0（Stats 頁） |
| 本地推播 | `flutter_local_notifications` ^17.2.4 |

設計基調以 v2 青綠配色為主（Primary 700 `#0D4F5F`、Accent 500 `#6ECECE`），柔和 Elevation 陰影，全站禁用 Emoji。

---

## 三、如何跑

```bash
flutter pub get
flutter run -d chrome          # web demo
flutter run -d windows         # windows desktop
flutter run                    # 或任一連線裝置
```

品質檢查：

```bash
flutter analyze                # 目前 No issues found
flutter test                   # 單元 + widget 測試
```

---

## 四、頁面清單（26 條 route）

### 原 MVP 17 頁

| ID | 路徑 | 說明 |
|----|------|------|
| P1 | `/splash` | Logo 動畫 + 依登入/驗證狀態分流 |
| P2 | `/login`、`/register/{phone,account,email,profile}` | 登入 / 4 步驟註冊 |
| P3 | `/verify-email` | `.edu.tw` 信箱 6 碼驗證（Demo 任意碼通過） |
| P4 | `/home` | 首頁（Hero + 分類篩選 + 任務列表 + FAB） |
| P5 | `/my-tasks` | 我發布 / 我接的（Tab + 狀態篩選） |
| P6 | `/chats` | 聊天列表 |
| P7 | `/wallet` | 錢包（漸層餘額卡 + 分日群組交易） |
| P8 | `/profile` | 個人中心（3 stats + 選單） |
| P9 | `/tasks/new` | 發布任務（表單 + 餘額檢查 + 確認 Modal） |
| P10 | `/tasks/:id` | 任務詳情（角色感知 CTA） |
| P11 | `/tasks/:id/progress` | 任務進行中（4 碼暗號顯示 + QR） |
| P12 | `/tasks/:id/verify` | 暗號驗證（4 格輸入 / QR 掃描 / 5 次鎖定） |
| P13 | `/tasks/:id/rate` | 雙盲評價 |
| P14 | `/chats/:taskId` | 聊天對話（文字 / 圖片 / 自動偵測 4 碼暗號） |
| P15 | `/notifications` | 通知中心 |
| P16 | `/profile/edit` | 編輯個人資訊 |
| P17 | `/settings`、`/settings/password` | 設定 / 改密碼 |

### 擴展頁

| 路徑 | 說明 |
|------|------|
| `/wallet/deposit` | 入金（虛擬帳號 / 第三方金流 placeholder） |
| `/wallet/withdraw` | 出金（12 銀行下拉 + 2% / 最低 30 UC 手續費） |
| `/support` | 客服（4 FAQ 手風琴 + 聯絡表單） |
| `/pending-review` | 學生證審核中 |
| `/stats` | 統計圖表（`fl_chart`） |
| `/onboarding` | 首次引導 |
| `/dev` | Dev Panel（見下） |

---

## 五、Dev Panel — Demo 控制台

`/dev` 入口在 Profile 選單的「Demo 控制台」。提供四組快速動作：

- **場景跳轉** — 12 條 deep route（任務詳情 / 驗證 / 進行中 / 評價 / 聊天 / 通知 / 入金 / 出金 / 客服 / 改密碼 / 編輯）
- **錢包操作** — ±1000 UC / 歸零 / 假入金 / 假出金（含手續費）
- **認證狀態** — 登入 / 登出 / 學生證審核五態切換
- **即時事件** — 送出假通知 / 假聊天回覆 / 全部已讀

---

## 六、資料與持久化

Demo 以 Hive 輕量儲存（`lib/services/local_store.dart`）：首次啟動載入 `lib/data/mock/` 種子資料，之後所有狀態變動同步寫回。Providers build 時讀取，並在每次 `state =` 後寫入。需要重置時：進入 Dev Panel 或清除 app 資料。

---

## 七、專案結構

```
lib/
├── main.dart / app.dart            # 入口 + ProviderScope + MaterialApp.router
├── theme/                          # v2 色票、Inter、Spacing、Radius、Shadow、Breakpoints
├── router/app_router.dart          # go_router + ShellRoute
├── models/                         # User / Task / AppTransaction / Message / AppNotification / Rating
├── data/mock/                      # 6 檔種子資料
├── providers/                      # Riverpod Notifier（auth / tasks / wallet / chats / notifications / ratings / theme / onboarding）
├── services/                       # LocalStore (Hive) / LocalPush / ImagePicker / ImageStore
├── widgets/                        # 共用元件（TaskCard / CodeInput / StarRating / UeBottomNav ...）
└── features/                       # 按頁面分資料夾
```

完整規格見 [`docs/IMPLEMENTATION_SPEC.md`](docs/IMPLEMENTATION_SPEC.md)。

---

## 八、後端職責邊界（Demo 不實作）

`.edu.tw` 信箱真實性、SMS 驗證真值、UC 並發扣款、樂觀鎖跨裝置、暗號安全性、金流審計、防作弊 —— 皆由後端負責。前端僅在 Provider 層模擬行為，方便 Demo 演示。
