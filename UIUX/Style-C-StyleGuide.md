# UniEarn Style Guide — 方案 C：極簡信任派

> **Flat Design + Micro-interactions**
> 零陰影、零漸層、1px 邊框，以銀行級介面建立託管信任感

---

## 1. 設計理念

| 項目 | 說明 |
|------|------|
| **風格名稱** | Flat Design + Micro-interactions |
| **設計關鍵字** | Minimal、Trust、Clean、Banking、WCAG AAA、High Readability |
| **適用場景** | 金融交易類 App、需要建立託管信任的服務、重視資訊清晰度的平台 |
| **核心策略** | 極度扁平化：以 1px 邊框取代所有陰影，依靠高對比字型與 100ms 微互動建立層級，讓使用者在交易場景中感到安全可信 |

### 設計原則

1. **Absolute Flatness** — 零陰影、零漸層、零 text-shadow，所有層級靠邊框和背景色區分
2. **Trust through Clarity** — 資訊結構清晰如對帳單，每筆金額、每個狀態一目了然
3. **Micro-interactions Only** — 互動僅限 color/opacity 變化（100ms），不使用 scale/translate
4. **Content First** — 留白充足，文字可讀性優先，不犧牲資訊密度換取裝飾

---

## 2. 色彩系統 (Color Palette)

### 2.1 主色 (Primary Colors)

| 角色 | 色碼 | CSS Variable | 用途 |
|------|------|-------------|------|
| **Primary** | `#2563EB` | `--color-primary` | 品牌藍、選中狀態、重要連結、active tab |
| **Secondary** | `#60A5FA` | `--color-secondary` | 輔助藍、hover 提示 |
| **CTA / Accent** | `#16A34A` | `--color-cta` | 接單按鈕、成功狀態、已託管標示 |
| **Background** | `#FFFFFF` | `--color-bg` | 主背景、卡片背景 |
| **Surface** | `#F8FAFC` | `--color-surface` | 次要背景、頁面底色 |
| **Text** | `#0F172A` | `--color-text` | 主要文字（近乎純黑） |
| **Muted** | `#475569` | `--color-muted` | 輔助文字（地點、時間、說明） |
| **Border** | `#E2E8F0` | `--color-border` | 所有邊框預設色 |

### 2.2 狀態色 (State Colors)

| 狀態 | 色碼 | 用途 |
|------|------|------|
| Active / Selected | `#2563EB` (Primary) | 被選中的 tab、展開的卡片邊框 |
| Active pressed | `#1D4ED8` (Blue-700) | Primary 按鈕按下時 |
| CTA pressed | `#15803D` (Green-700) | CTA 按鈕按下時 |
| Hover | `opacity: 0.9` | 所有可互動元素 hover |
| Active (generic) | `background: rgba(0,0,0,0.05)` | 一般元素按下時 |

### 2.3 色彩規則

- **零陰影**：全站使用 `box-shadow: none !important`
- **零漸層**：所有背景為純色
- **邊框即層級**：預設 `1px solid #E2E8F0`，選中 / 展開時切換為 `1px solid #2563EB`
- **對比度**：主文字 `#0F172A` on `#FFFFFF` = **15.4:1**（超過 WCAG AAA）
- **CTA 按鈕**：`#FFFFFF` on `#16A34A` = **4.5:1+**

---

## 3. 字型系統 (Typography)

### 3.1 字型選擇

| 角色 | 字型 | 備援 | Google Fonts |
|------|------|------|-------------|
| **標題** | Poppins | sans-serif | [連結](https://fonts.google.com/specimen/Poppins) |
| **內文** | Open Sans | sans-serif | [連結](https://fonts.google.com/specimen/Open+Sans) |

```css
@import url('https://fonts.googleapis.com/css2?family=Open+Sans:wght@400;500;600;700&family=Poppins:wght@500;600;700&display=swap');
```

### 3.2 字級規範 (Type Scale)

| Token | 大小 | 字重 | 字型 | 用途 |
|-------|------|------|------|------|
| `heading-lg` | 24px / 1.5rem | 700 (Bold) | Poppins | 頁面標題（任務大廳） |
| `heading-md` | 20px / 1.25rem | 700 (Bold) | Poppins | 區塊標題 |
| `heading-sm` | 18px / 1.125rem | 700 (Bold) | Poppins | 金額（UC 數字） |
| `body-base` | 16px / 1rem | 600 (SemiBold) | Open Sans | 卡片標題 |
| `body-sm` | 14px / 0.875rem | 400 | Open Sans | 輔助文字（地點、時間、說明） |
| `body-xs` | 12px / 0.75rem | 600 (SemiBold) | Open Sans | 標籤文字 |
| `caption` | 10px / 0.625rem | 500 | Open Sans | 底部導航文字 |

### 3.3 字型規則

- **標題用 Poppins**，`letter-spacing: -0.02em`（tracking-tight）
- **內文用 Open Sans**，行高 `1.5`
- **金額數字**：Poppins Bold，確保數字在列表中突出
- **卡片標題**：Open Sans SemiBold（非 Poppins），讓標題與金額在視覺重量上有區隔

---

## 4. 間距系統 (Spacing)

| Token | Value | 用途 |
|-------|-------|------|
| `--space-xs` | 4px / 0.25rem | 微間距 |
| `--space-sm` | 8px / 0.5rem | Icon 與文字、小元件 gap |
| `--space-md` | 16px / 1rem | 卡片 padding、列表 gap |
| `--space-lg` | 24px / 1.5rem | 區塊 padding |
| `--space-xl` | 32px / 2rem | 區塊間大間距 |

**列表間距**：卡片間 `gap: 12px`（介於 sm 和 md 之間，保持緊湊但不擁擠）

---

## 5. 元件規範 (Components)

### 5.1 卡片 (Card)

#### 一般狀態

| 屬性 | 值 |
|------|-----|
| Background | `#FFFFFF` |
| Border | `1px solid #E2E8F0` |
| Border Radius | `0px`（**無圓角**，方正風格） |
| Padding | `16px` |
| Shadow | **無** |
| Hover | `border-color → #2563EB` + `opacity: 0.9` |
| Cursor | `pointer` |

#### 展開狀態（任務詳情）

| 屬性 | 值 |
|------|-----|
| Border | `1px solid #2563EB` |
| Top Accent | `height: 4px; background: #2563EB`（頂部實色條） |
| 詳情分隔線 | `border-top: 1px dashed #E2E8F0` |
| 託管標示 | `#16A34A` 文字 + `shield-check` icon |

### 5.2 按鈕 (Button)

#### Primary CTA（接單）

| 屬性 | 值 |
|------|-----|
| Background | `#16A34A` (CTA Green) |
| Text Color | `#FFFFFF` |
| Font | Open Sans, 16px, SemiBold |
| Padding | `12px` (全寬) |
| Border | 無 |
| Border Radius | `0px`（方正） |
| Active | `background → #15803D` |
| Transition | `100ms ease-out` |
| Cursor | `pointer` |

#### Primary Action（品牌色）

| 屬性 | 值 |
|------|-----|
| Background | `#2563EB` |
| Active | `background → #1D4ED8` |
| 其餘同 CTA |

#### FAB（浮動發布按鈕）

| 屬性 | 值 |
|------|-----|
| Size | `52px × 52px` |
| Background | `#2563EB` |
| Icon | Lucide `plus`, 24px, white |
| Border | 無 |
| Border Radius | `0px`（方正，與卡片一致） |
| Shadow | 無 |
| Active | `background → #1D4ED8` |
| Position | `bottom: 88px; right: 20px` |

### 5.3 導航列 (Navigation)

#### App Header

| 屬性 | 值 |
|------|-----|
| Height | `56px` |
| Background | `#FFFFFF` |
| Border Bottom | `1px solid #E2E8F0` |
| Logo | `U` 方塊（`28px`, `bg: #2563EB`, white text, Poppins Bold） + 文字「UniEarn」 |
| Wallet Badge | `1px border` 矩形，Poppins SemiBold |

#### Bottom Navigation

| 屬性 | 值 |
|------|-----|
| Height | `68px` |
| Background | `#FFFFFF` |
| Border Top | `1px solid #E2E8F0` |
| Icon Size | `20px` |
| Label | 10px, Medium |
| Active Color | `#2563EB` |
| Inactive Color | `#475569` (muted) |
| Active Indicator | 頂部 `2px` 藍色橫線（`position: absolute; top: 0`） |

### 5.4 UC 錢包標籤 (Wallet Badge)

| 屬性 | 值 |
|------|-----|
| Background | `#F8FAFC` (surface) |
| Border | `1px solid #E2E8F0` |
| Border Radius | `0px`（方正） |
| Font | Poppins, 14px, SemiBold |
| Icon | Lucide `wallet`, 16px, `#2563EB` |

### 5.5 輸入框 (Input)

| 屬性 | 值 |
|------|-----|
| Padding | `12px 16px` |
| Border | `1px solid #E2E8F0` |
| Border Radius | `0px` |
| Font Size | `16px` |
| Focus Border | `#2563EB` |
| Focus Ring | 無（僅 border 變色） |
| Transition | `border-color 100ms ease-out` |

### 5.6 信任元素 (Trust Indicators)

本方案的核心差異化元素——在交易場景中展示託管狀態：

| 元素 | 規範 |
|------|------|
| 已託管標示 | `shield-check` icon + `"已託管 XX UC"` 綠色文字 |
| 字型 | Open Sans, 14px, Medium, `#16A34A` |
| 位置 | 展開卡片詳情區內，與任務詳情同層級 |

### 5.7 標籤 (Tag / Badge)

| 屬性 | 值 |
|------|-----|
| Background | `#FFFFFF` |
| Border | `1px solid #E2E8F0` |
| Padding | `4px 8px` |
| Font | 12px, SemiBold, `letter-spacing: 0.05em` |
| Text Color | `#475569` (muted) |

---

## 6. 圖標系統 (Iconography)

| 項目 | 規範 |
|------|------|
| **Icon Set** | [Lucide Icons](https://lucide.dev/) |
| **Stroke Width** | 預設 (2px) |
| **常用尺寸** | 16px (inline)、20px (nav)、24px (FAB) |
| **顏色** | 跟隨父層文字色（muted 或 primary） |

### 常用 Icon 對照

| 場景 | Icon Name |
|------|-----------|
| 地點 | `map-pin` |
| 時間 | `clock` |
| 接單確認 | `check-circle` |
| 託管安全 | `shield-check` |
| 發布 | `plus` |
| 錢包 | `wallet` |
| 返回 | `arrow-left` |
| 首頁 | `home` |
| 任務大廳 | `list` |
| 個人 | `user` |
| 訊號 | `signal` |
| WiFi | `wifi` |
| 電量 | `battery-full` |

---

## 7. 動效規範 (Motion)

### 唯一允許的動效類型

本方案**僅允許** `color`、`opacity`、`background-color`、`border-color` 的 transition。

**禁止**：`transform`（translate / scale / rotate）、`box-shadow` 動畫、`filter` 動畫

| 效果 | 屬性 | 時長 | Easing |
|------|------|------|--------|
| 卡片 hover | `border-color` 變為 Primary + `opacity: 0.9` | 100ms | `ease-out` |
| 卡片標題 hover | `color` 變為 Primary | 100ms | `ease-out` |
| 按鈕 active | `background-color` 加深一階 | 100ms | `ease-out` |
| 一般元素 active | `background: rgba(0,0,0,0.05)` | 100ms | `ease-out` |

### CSS 實作

```css
:root {
  --transition-fast: 100ms ease-out;
}

.interactive-element {
  transition: background-color var(--transition-fast),
              border-color var(--transition-fast),
              color var(--transition-fast),
              opacity var(--transition-fast);
}

.interactive-element:hover {
  opacity: 0.9;
}

.interactive-element:active {
  background-color: rgba(0, 0, 0, 0.05);
  opacity: 1;
}
```

---

## 8. 全站 CSS Reset（核心）

本方案需要在全站加入以下 reset，確保不會有任何陰影殘留：

```css
/* Enforce absolute flatness */
* {
  box-shadow: none !important;
  text-shadow: none !important;
  -webkit-tap-highlight-color: transparent;
}
```

---

## 9. 頁面結構 (Page Layout)

### 任務大廳頁（主頁）

```
┌──────────────────────────┐
│ 9:41        📶 📡 🔋     │  ← Status Bar
├──────────────────────────┤
│ [U] UniEarn    [💰 50 UC] │  ← App Header (1px border-bottom)
├──────────────────────────┤
│ 任務大廳                   │  ← 區塊標題 (Poppins Bold)
│ 最新校園互助需求            │  ← 副標題 (muted)
├──────────────────────────┤
│ ┌────────────────────┐   │
│ │ 一般任務卡片        │   │  ← 1px border, hover → blue border
│ │ 標題        15 UC  │   │
│ │ 📍地點  🕐時間     │   │
│ └────────────────────┘   │
│ ┌════════════════════┐   │  ← 展開卡片 (top accent blue bar)
│ ║ 展開任務卡片        ║   │
│ ║ 標題        25 UC  ║   │
│ ║ ─ ─ ─ ─ ─ ─ ─ ─  ║   │  ← dashed separator
│ ║ 任務詳情：...       ║   │
│ ║ 🛡 已託管 25 UC    ║   │  ← Trust indicator (green)
│ ║ [    一鍵接單     ] ║   │  ← Full-width CTA (green)
│ └════════════════════┘   │
│ ┌────────────────────┐   │
│ │ 一般任務卡片        │   │
│ └────────────────────┘   │
│                    [＋]   │  ← FAB (square, blue)
├──────────────────────────┤
│ 🏠  📋  💰  👤          │  ← Bottom Nav (1px border-top)
│      ──                   │  ← Active tab: blue top line
└──────────────────────────┘
```

### 視覺層級（無陰影情況下的層級建立方式）

| 層級 | 方法 |
|------|------|
| Level 0（最底層） | 灰色背景 `#F8FAFC` |
| Level 1（內容） | 白色背景 `#FFFFFF` + `1px border` |
| Level 2（選中/展開） | 白色背景 + `1px border #2563EB` + 頂部 `4px accent bar` |
| Level 3（CTA） | 實色背景 `#16A34A` 或 `#2563EB` |

---

## 10. 與方案 A 的核心差異

| 維度 | 方案 A（校園活力派） | 方案 C（極簡信任派） |
|------|---------------------|---------------------|
| 圓角 | `24px` (rounded-3xl) | `0px`（方正） |
| 陰影 | Block shadow (`4px 4px 0`) | 無 |
| 邊框 | `2px solid`（粗） | `1px solid`（細） |
| 動效類型 | translate + rotate | color / opacity only |
| 動效時長 | 200-300ms | 100ms |
| 字型感受 | 幾何（Space Grotesk）+ 圓潤（DM Sans） | 專業（Poppins）+ 中性（Open Sans） |
| 色彩策略 | 多色塊分區（紫/綠/黃/粉） | 雙色系（藍+綠），留白為主 |
| 信任建立 | 透過活力感和社群感 | 透過銀行級介面嚴謹感 |
| 目標情緒 | 「好有趣，我想試試！」 | 「這很安全，我放心交易」 |

---

## 11. 禁止事項 (Anti-Patterns)

| 禁止 | 原因 |
|------|------|
| 使用 Emoji 作為 Icon | 必須使用 Lucide SVG icons |
| 使用任何 `box-shadow` | 全站 `none !important` |
| 使用 `background: linear-gradient(...)` | 零漸層 |
| 使用 `border-radius` > 0 | 本方案所有元素為方正 |
| 使用 `transform` 做 hover/active | 僅允許 color/opacity |
| 動畫時長超過 100ms | 微互動必須極速 |
| 省略 `cursor: pointer` | 所有可點擊元素必須有 |
| 對比度低於 4.5:1 | 本方案追求 AAA 級對比 |
| 省略 Trust indicator | 展開卡片必須顯示託管狀態 |

---

## 12. 響應式斷點 (Responsive)

| Breakpoint | Width | 用途 |
|------------|-------|------|
| Mobile | 375px | iPhone SE / 小螢幕 |
| Mobile L | 390px | **主要設計基準**（App mockup 寬度） |
| Tablet | 768px | iPad |
| Desktop | 1024px | 筆電 |
| Desktop L | 1440px | 大螢幕 |

---

## 13. 交付前檢查清單 (Pre-Delivery Checklist)

- [ ] 所有 Icon 使用 Lucide（非 Emoji）
- [ ] 所有可點擊元素有 `cursor: pointer`
- [ ] 全站無 `box-shadow`（已加 `!important` reset）
- [ ] 全站無 `border-radius`（所有元素方正）
- [ ] 全站無漸層
- [ ] 所有互動僅限 color / opacity（無 transform）
- [ ] 動畫時長 ≤ 100ms
- [ ] 文字對比度 ≥ 4.5:1（目標 AAA）
- [ ] Focus state 可見
- [ ] `prefers-reduced-motion` 已處理
- [ ] 無水平捲動（mobile）
- [ ] 字型載入：Poppins + Open Sans
- [ ] 展開卡片包含託管信任標示
