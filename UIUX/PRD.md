# UniEarn MVP 產品規格文件 (PRD)

## 1. 產品概述 (Product Overview)
* **產品名稱：** UniEarn
* **產品定位：** 校園微型勞務媒合與信用評分平台（主打「順路」經濟）。
* **目標受眾：** 全台大專院校學生（MVP 階段優先鎖定單一校區之特定宿舍，如：男一舍）。
* **核心價值主張：** 極速發單、託管支付、免除現金面交找零、建立校園信用履歷。

## 2. 名詞定義 (Glossary)
為了避免溝通誤差，專案內統一使用以下名詞：
* **發單者 (Publisher)：** 建立任務並支付 UniCoin 的用戶。
* **接單者 / 獵人 (Hunter)：** 接受任務並賺取 UniCoin 的用戶。
* **UniCoin (UC)：** 平台內通用虛擬代幣（MVP 階段不可兌換為法定貨幣）。
* **暗號 (Verification Code)：** 系統隨機生成的 4 位數驗證碼，用於確認任務完成並觸發撥款。
* **託管 (Escrow)：** 任務成立後，系統暫時扣留發單者的 UC，待任務完成後才撥款給獵人。

## 3. 核心使用者旅程 (User Journey)
（此部分對應我們先前繪製的 Mermaid 流程圖）

### 3.1 發單者旅程
1. 打開 App，進入「發布任務」頁面。
2. 選擇 / 輸入任務資訊（起點、終點、任務描述、懸賞金）。
3. 點擊「發布」，系統檢查 UC 餘額並扣除至託管帳戶。
4. 等待獵人接單（狀態為 `PENDING`）。
5. 獵人接單後（狀態變為 `IN_PROGRESS`），系統顯示 4 碼暗號。
6. 獵人完成任務（如面交），口頭告知暗號。
7. 收到系統通知任務完成（獵人輸入暗號成功），進行 1-5 星評價。

### 3.2 獵人旅程
1. 打開 App，瀏覽「任務大廳」。
2. 看到合適的任務，點擊「一鍵接單」。
3. 依照任務指示執行跑腿 / 代購。
4. 任務完成時，向發單者索取 4 碼暗號。
5. 在 App 內輸入暗號驗證。
6. 驗證成功，收到系統撥款的 UC，進行 1-5 星評價。

## 4. 功能規格與接受度標準 (Functional Requirements & Acceptance Criteria)

此處採用「使用者故事 (User Story)」的格式來定義，方便後續拆解為開發票（Tickets / Issues）。

### Epic 1：使用者與錢包系統
* **Story 1.1：** 身為使用者，我可以使用學校信箱註冊並驗證帳號，以確保平台皆為真實學生。
    * **Acceptance Criteria (AC)：** 必須為 `.edu.tw` 結尾的信箱才能註冊。註冊成功後發送驗證信。
* **Story 1.2：** 身為新使用者，註冊成功後我會獲得 50 UC 的體驗金，以便開始測試平台。
    * **AC：** 註冊完成後，資料庫中的 `wallet_balance` 預設為 50。
* **Story 1.3：** 身為使用者，我可以在個人頁面看到我目前的 UC 餘額與歷史交易紀錄。
    * **AC：** 顯示正確餘額；交易紀錄需包含日期、金額變化、關聯的任務 ID。

### Epic 2：任務大廳與發單
* **Story 2.1：** 身為發單者，我可以快速建立一筆任務。
    * **AC：** 必填欄位為：標題、地點（支援預設清單或自訂）、懸賞金。點擊發布時，若餘額不足需跳出錯誤提示；若餘額充足，則扣款並進入託管狀態。
* **Story 2.2：** 身為獵人，我可以在大廳看到所有狀態為 `PENDING` 的任務列表。
    * **AC：** 列表需顯示任務標題、地點、賞金、發布時間。列表依發布時間由新到舊排序。

### Epic 3：接單與暗號驗證
* **Story 3.1：** 身為獵人，我可以點擊「接單」來鎖定任務。
    * **AC：** 點擊後任務狀態變為 `IN_PROGRESS`。若多人同時點擊，僅第一人成功，其他人需收到「已被接走」的提示。
* **Story 3.2：** 身為發單者，任務被接走後，我可以看到一組 4 碼隨機字串（暗號）。
    * **AC：** 暗號僅限發單者可見。
* **Story 3.3：** 身為獵人，我可以在任務詳情頁輸入 4 碼暗號。
    * **AC：** 輸入正確：觸發系統從託管帳戶撥款給獵人，任務狀態變為 `COMPLETED`。輸入錯誤：提示錯誤，連續錯誤 5 次則鎖定輸入功能。

### Epic 4：評價與信用體系 (MVP 簡化版)
* **Story 4.1：** 身為完成交易的雙方，我可以在任務完成後給予對方 1-5 星評價。
    * **AC：** 採用雙盲評價。雙方都給出評價後，評價分數才寫入對方的總平均分數中。

## 5. 系統架構與技術要求 (System Architecture & Tech Specs)

* **前端框架：** Flutter (跨平台 iOS/Android)
* **後端架構：** Node.js (Express) 或 Go (Fiber/Gin) 建置 RESTful API。
* **資料庫：** PostgreSQL (關聯式資料表極度適合處理訂單與金流 Transaction)。
* **部署環境：** Linux VPS 搭配 Docker Compose (Web Service, DB Service)。

## 6. 資料庫模型 (Database Schema Draft)

這是最核心的三張表，後端開發可以從這裡起步：

### 表 1：`users` (使用者)
| 欄位名稱 | 型別 | 說明 |
| :--- | :--- | :--- |
| `id` | UUID | Primary Key |
| `email` | String | 學校信箱 (Unique) |
| `wallet_balance` | Decimal | 錢包餘額 (預設 50) |
| `rating` | Decimal | 平均評價分數 |

### 表 2：`tasks` (任務)
| 欄位名稱 | 型別 | 說明 |
| :--- | :--- | :--- |
| `id` | UUID | Primary Key |
| `publisher_id` | UUID | 發單者 ID (Foreign Key) |
| `hunter_id` | UUID | 接單者 ID (Foreign Key, 可為 Null) |
| `title` | String | 任務標題 |
| `reward` | Decimal | 懸賞金 (UC) |
| `status` | Enum | `PENDING`, `IN_PROGRESS`, `COMPLETED`, `CANCELLED` |
| `verification_code` | String(4) | 4碼暗號 |
| `created_at` | Timestamp | 建立時間 |

### 表 3：`transactions` (交易紀錄 - 金流核心)
| 欄位名稱 | 型別 | 說明 |
| :--- | :--- | :--- |
| `id` | UUID | Primary Key |
| `task_id` | UUID | 關聯任務 (Foreign Key) |
| `from_user_id` | UUID | 付款方 |
| `to_user_id` | UUID | 收款方 (系統託管為 Null) |
| `amount` | Decimal | 交易金額 |
| `type` | Enum | `ESCROW_LOCK` (扣款至託管), `PAYOUT` (撥款), `REFUND` (退款) |

---
**接下來的行動建議：**
這份 PRD 已經足以讓你們團隊開始動工了。既然 @原阿 也會參與，你們可以討論看看：
1. **API 規格定義：** 根據上方的使用者故事，先開出一份 Swagger 或 Postman 的 API 文件（例如：`POST /api/tasks`）。
2. **Flutter 畫面繪製：** 依照 4 個核心階段，先拉出無互動的靜態 UI 頁面（Mockup）。

```mermaid
sequenceDiagram
    autonumber
    participant P as 發單者 (Publisher)
    participant S as 系統端 (System & DB)
    participant H as 接單者 (Hunter)

    rect rgb(240, 248, 255)
    Note over P, H: 階段一：發單與託管 (Publish & Escrow)
    P->>S: 發布任務 (地點/內容/賞金)
    S->>S: 檢查錢包餘額，扣款並轉入「託管帳戶」
    S->>S: 建立訂單 (狀態: PENDING)
    S->>H: 任務上架至大廳列表
    end

    rect rgb(255, 250, 240)
    Note over P, H: 階段二：接單與鎖定 (Accept & Lock)
    H->>S: 點擊「一鍵接單」
    S->>S: 樂觀鎖防併發，鎖定任務 (狀態: IN_PROGRESS)
    S->>P: 系統生成「4碼隨機暗號」，僅顯示給發單者
    S-->>H: 回傳接單成功，提示前往執行任務
    end

    rect rgb(245, 255, 250)
    Note over P, H: 階段三：實體跑腿與暗號驗證 (Physical Task & Verify)
    Note over P, H: 🏃‍♂️ 獵人執行任務中... (如：買咖啡/搬重物)
    P->>H: 實體面交，發單者口頭告知 4 碼暗號
    H->>S: 於 App 內輸入暗號進行驗證
    end

    rect rgb(255, 240, 245)
    Note over P, H: 階段四：撥款與雙盲評價 (Payout & Rating)
    S->>S: 暗號比對正確 (狀態: COMPLETED)
    S->>S: 觸發金流：將 UniCoin 從「託管」撥款至「獵人錢包」
    S-->>P: 通知任務完成，請求評價
    S-->>H: 通知入帳成功，請求評價
    P->>S: 送出雙盲評價 (1~5星)
    H->>S: 送出雙盲評價 (1~5星)
    S->>S: 雙方皆完成評價後，更新平台信用積分
    end
```