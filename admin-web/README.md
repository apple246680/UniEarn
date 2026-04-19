# UniEarn Admin Web

UniEarn 後台管理介面 · React + Vite + TypeScript + Tailwind

## 快速開始

```bash
cd admin-web
npm install
npm run dev
```

預設開 `http://localhost:5173`,會自動進入登入頁。任何 email + 8 位密碼皆可登入 (mock 模式)。

## 頁面

| 路由 | 說明 |
|---|---|
| `/login` | 後台登入 (mock auth) |
| `/` | Dashboard · 5 張統計卡 + 最近交易 + 待處理事項 |
| `/verifications` | 身份審核 · 學生證預覽 · 核准/拒絕 |
| `/users` | 用戶管理 · 搜尋/狀態篩選 · **查看 drawer** · CSV 匯出 |
| `/tasks` | 任務管理 · 狀態篩選 · 強制取消 · CSV 匯出 |
| `/transactions` | 交易紀錄 · 類型篩選 · 總額小計 · CSV 匯出 |
| `/withdraws` | 出金審核 · 核准/拒絕 + 備註 · CSV 匯出 |
| `/reports` | 客服單 · 標為處理中 + 回覆結案 |
| `/settings` | 管理員資訊 + API 連線狀態 |

## 架構

```
admin-web/
├── src/
│   ├── api/           # API 客戶端 (mock + real 雙模式)
│   │   ├── client.ts      # apiGet / apiPost / apiPatch
│   │   ├── auth.ts / users.ts / tasks.ts / ...
│   ├── mock/          # 前端假資料
│   │   └── seed.ts
│   ├── types/         # 與 Flutter models 對齊的 TS 介面
│   ├── context/       # AuthProvider
│   ├── components/    # Sidebar/Topbar/Layout/StatCard/...
│   ├── pages/         # 8 個頁面
│   ├── App.tsx        # Router
│   └── main.tsx
├── index.html
├── vite.config.ts
├── tailwind.config.js
└── package.json
```

## 切換到真實後端

1. 在專案根目錄建立 `.env`:
   ```
   VITE_API_BASE_URL=https://api.uniearn.tw
   ```
2. `npm run dev` 重啟即可。`src/api/client.ts` 會自動偵測 `USE_MOCK = BASE_URL === ''`,有 base URL 時所有 call 都走真實 HTTP。

### 預期後端路徑

| 方法 | 路徑 | 說明 |
|---|---|---|
| POST | `/admin/auth/login` | `{email, password}` -> `{token, user}` |
| GET  | `/admin/users` | User[] |
| PATCH | `/admin/users/:id/status` | `{status}` -> User |
| PATCH | `/admin/users/:id/balance` | `{delta}` -> User |
| GET  | `/admin/verifications` | User[] (verificationStatus in [pending, rejected]) |
| PATCH | `/admin/verifications/:id/review` | `{status, note?}` -> User |
| GET  | `/admin/tasks` | Task[] |
| PATCH | `/admin/tasks/:id/force-cancel` | `{reason}` -> Task |
| GET  | `/admin/transactions` | Transaction[] |
| GET  | `/admin/withdraws` | WithdrawRequest[] |
| PATCH | `/admin/withdraws/:id/review` | `{status, note}` -> WithdrawRequest |
| GET  | `/admin/support/tickets` | SupportTicket[] |
| PATCH | `/admin/support/tickets/:id/reply` | `{reply}` -> SupportTicket |
| PATCH | `/admin/support/tickets/:id/in-progress` | {} -> SupportTicket |

所有受保護路由會自動帶上 `Authorization: Bearer <token>` (token 存 sessionStorage)。

## 型別對齊

`src/types/index.ts` 的介面與 Flutter App 的 `lib/models/*.dart` 一一對應:

| Admin TS | Flutter Dart |
|---|---|
| `User` | `User` in `user.dart` |
| `Task / TaskStatus / TaskCategory` | 同 |
| `Transaction / TransactionType` | 同 (含 deposit/withdraw) |
| `Message / MessageType` | 同 (admin 尚未列表化) |
| `AppNotification / NotificationType` | 同 |
| `Rating` | 同 |
| `WithdrawRequest` | 後台獨有 (Flutter 只寫 tx description) |
| `SupportTicket` | 後台獨有 (Flutter 只送出) |

串接後端時,確保 API 回傳的 JSON 欄位名與這些 TS 介面一致即可。

## Design tokens

| Token | Value |
|---|---|
| primary-700 | #0d4f5f |
| accent-500 | #6ecece |
| font | Inter (Google Fonts) |
| icon | Material Symbols Outlined |

設計與 Flutter App 同源 (`docs/IMPLEMENTATION_SPEC.md` §3)。

## Build

```bash
npm run build     # 產生 dist/
npm run preview   # 本機預覽 production build
```

## 下一步 (開發中的路線)

- [ ] 後端 API (Node / Go / Python 擇一)
- [ ] 真實 JWT 登入 + refresh token
- [ ] WebSocket 推播 (出金審核通知 / 客服新單)
- [ ] 圖表 (Dashboard 加 recharts 或 chart.js)
- [ ] 用戶詳情 drawer / 任務詳情 drawer
- [ ] 管理員權限分級 (superadmin / operator)
- [ ] Audit log
- [ ] CSV 匯出
