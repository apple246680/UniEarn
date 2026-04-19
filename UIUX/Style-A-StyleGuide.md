# UniEarn Style Guide — 方案 A：校園活力派

> **Vibrant & Block-based Design System**
> 強烈色塊、幾何圖形與高對比度，展現大學生青春活力

---

## 1. 設計理念

| 項目 | 說明 |
|------|------|
| **風格名稱** | Vibrant & Block-based |
| **設計關鍵字** | Bold、Energetic、Playful、Geometric、High Contrast、Duotone |
| **適用場景** | 校園社群、年輕受眾、微任務媒合、社交互動類 App |
| **核心策略** | 以色塊分區取代陰影層級，用粗邊框（2-4px solid）建立視覺結構，讓介面直覺且充滿動感 |

### 設計原則

1. **Bold is Beautiful** — 不怕大字、不怕粗框，用視覺重量引導注意力
2. **Block over Shadow** — 用實色 block shadow（`4px 4px 0px`）取代模糊陰影，營造手繪、卡片感
3. **Color as Navigation** — 每個功能區域有專屬色塊，使用者可以「看顏色就知道在哪」
4. **Playful Motion** — hover / active 時卡片位移（translate），不用 scale，避免 layout shift

---

## 2. 色彩系統 (Color Palette)

### 2.1 主色 (Primary Colors)

| 角色 | 色碼 | CSS Variable | 用途 |
|------|------|-------------|------|
| **Primary** | `#7C3AED` | `--color-primary` | 品牌主色、Logo、導航高亮、重要標題 |
| **Secondary** | `#A78BFA` | `--color-secondary` | 次要元素、分類卡片、輔助按鈕 |
| **CTA / Accent** | `#22C55E` | `--color-cta` | 行動呼籲按鈕（接單、發布）、成功狀態 |
| **Background** | `#FAF5FF` | `--color-bg` | 頁面主背景、卡片內容區 |
| **Text** | `#4C1D95` | `--color-text` | 主要文字、邊框色 |
| **Surface** | `#FFFFFF` | `--color-surface` | 卡片背景、輸入框背景 |

### 2.2 輔助色 (Accent Colors)

| 色碼 | 用途 |
|------|------|
| `#FDE047` (Yellow) | UC 錢包標籤、急件標記、生活互助分類 |
| `#FBCFE8` (Pink) | 時間提示 icon 背景、「其他」分類 |
| `#F3E8FF` (Light Purple) | 頁面外框背景、dot pattern 底圖 |
| `#1E1B4B` (Deep Indigo) | 手機外框、極深對比 |

### 2.3 色彩規則

- **對比度**：文字 vs 背景至少維持 **4.5:1**（WCAG AA）
- **邊框色統一**：所有卡片、按鈕邊框一律使用 `--color-text`（`#4C1D95`），粗度 `2px`
- **不使用漸層**：所有填色為實色（flat），層級靠 block shadow 區分

---

## 3. 字型系統 (Typography)

### 3.1 字型選擇

| 角色 | 字型 | 備援 | Google Fonts |
|------|------|------|-------------|
| **標題** | Space Grotesk | sans-serif | [連結](https://fonts.google.com/specimen/Space+Grotesk) |
| **內文** | DM Sans | sans-serif | [連結](https://fonts.google.com/specimen/DM+Sans) |

```css
@import url('https://fonts.googleapis.com/css2?family=DM+Sans:wght@400;500;700&family=Space+Grotesk:wght@400;500;600;700&display=swap');
```

### 3.2 字級規範 (Type Scale)

| Token | 大小 | 字重 | 字型 | 用途 |
|-------|------|------|------|------|
| `heading-xl` | 32px / 2rem | 700 (Bold) | Space Grotesk | Hero 標題 |
| `heading-lg` | 24px / 1.5rem | 700 (Bold) | Space Grotesk | 區塊標題（任務大廳） |
| `heading-md` | 20px / 1.25rem | 700 (Bold) | Space Grotesk | 卡片標題 |
| `heading-sm` | 18px / 1.125rem | 700 (Bold) | Space Grotesk | 次要卡片標題、金額 |
| `body-base` | 16px / 1rem | 400 | DM Sans | 內文 |
| `body-sm` | 14px / 0.875rem | 500 | DM Sans | 輔助文字（地點、時間） |
| `body-xs` | 12px / 0.75rem | 700 (Bold) | DM Sans | 標籤、Badge |
| `caption` | 10px / 0.625rem | 700 (Bold) | DM Sans | 底部導航文字 |

### 3.3 字型規則

- **標題一律 Space Grotesk**，`letter-spacing: -0.02em`（tighter tracking）
- **內文一律 DM Sans**，行高 `1.5`
- **數字（金額）**：Space Grotesk Bold，與標題同族，強化識別

---

## 4. 間距系統 (Spacing)

| Token | Value | 用途 |
|-------|-------|------|
| `--space-xs` | 4px / 0.25rem | Icon 與文字間距 |
| `--space-sm` | 8px / 0.5rem | 小元件內 padding、gap |
| `--space-md` | 16px / 1rem | 標準 padding |
| `--space-lg` | 24px / 1.5rem | 卡片內 padding、區塊間距 |
| `--space-xl` | 32px / 2rem | 區塊間大間距 |
| `--space-2xl` | 48px / 3rem | 頁面級區塊分隔 |

---

## 5. 元件規範 (Components)

### 5.1 卡片 (Card)

```
┌─────────────────────────────┐
│  2px solid #4C1D95 border   │
│  border-radius: 24px        │
│  padding: 20px              │
│  bg: #FFFFFF                │
│  shadow: 4px 4px 0 #4C1D95 │
└─────────────────────────────┘
   ↑ block shadow（不模糊）
```

| 屬性 | 值 |
|------|-----|
| Background | `#FFFFFF` (surface) |
| Border | `2px solid #4C1D95` |
| Border Radius | `24px` (rounded-3xl) |
| Padding | `20px` |
| Shadow (default) | `4px 4px 0px 0px #4C1D95` |
| Shadow (hover) | `2px 2px 0px 0px #4C1D95` |
| Hover Transform | `translate(2px, 2px)` |
| Transition | `all 200ms cubic-bezier(0.4, 0, 0.2, 1)` |

**展開卡片**（任務詳情）額外規範：
- 頂部有色帶（如 `#FDE047`），帶 `border-bottom: 2px solid`
- 內嵌詳情區使用 `bg: #FAF5FF`，同樣 `2px border` + `12px radius`
- 底部 CTA 按鈕全寬

### 5.2 按鈕 (Button)

#### Primary CTA（接單 / 發布）

| 屬性 | 值 |
|------|-----|
| Background | `#22C55E` (CTA Green) |
| Text Color | `#FFFFFF` |
| Font | Space Grotesk, 18px, Bold |
| Padding | `16px 24px` |
| Border | `2px solid #4C1D95` |
| Border Radius | `12px` |
| Shadow | `4px 4px 0px 0px #4C1D95` |
| Active | `translate(4px, 4px)` + shadow `0 0 0 0`（按下去的感覺） |
| Cursor | `pointer` |

#### Secondary Button

| 屬性 | 值 |
|------|-----|
| Background | `transparent` |
| Text Color | `#7C3AED` |
| Border | `2px solid #7C3AED` |
| Border Radius | `8px` |
| Padding | `12px 24px` |

#### FAB（浮動發布按鈕）

| 屬性 | 值 |
|------|-----|
| Size | `64px × 64px` |
| Background | `#7C3AED` |
| Icon | Lucide `plus`, 32px, white |
| Border | `2px solid #4C1D95` |
| Border Radius | `16px`（rounded-2xl，非圓形） |
| Shadow | `4px 4px 0px 0px #4C1D95` |
| Hover | Icon 旋轉 90°（300ms） |
| Position | `bottom: 96px; right: 24px` |

### 5.3 分類卡片 (Category Chip)

| 屬性 | 值 |
|------|-----|
| Size | `96px` 寬，自適應高 |
| Border | `2px solid #4C1D95` |
| Border Radius | `16px` |
| Shadow | `4px 4px 0px 0px #4C1D95` |
| Layout | Flex column, center aligned |
| Icon | Lucide, 32px |
| Text | 14px, Bold |
| Scroll | `scroll-snap-type: x mandatory` |

**分類色彩對照**：

| 分類 | 背景色 | 文字色 |
|------|--------|--------|
| 代買跑腿 | `#7C3AED` (Primary) | `#FFFFFF` |
| 課業輔導 | `#A78BFA` (Secondary) | `#4C1D95` |
| 生活互助 | `#FDE047` (Yellow) | `#4C1D95` |
| 其他 | `#FBCFE8` (Pink) | `#4C1D95` |

### 5.4 導航列 (Navigation)

#### Top Navigation

| 屬性 | 值 |
|------|-----|
| Background | `#FAF5FF` |
| Border Bottom | `4px solid #4C1D95` |
| Padding | `16px 24px` |
| Logo | Space Grotesk, Black weight, 24px, `#7C3AED` |
| 位置 | `sticky top-0` |

#### Bottom Navigation

| 屬性 | 值 |
|------|-----|
| Background | `#FFFFFF` |
| Border Top | `4px solid #4C1D95` |
| Padding | `16px 24px` (含 safe area 底部 32px) |
| Icon Size | `24px` |
| Label | 10px, Bold |
| Active Color | `#7C3AED` |
| Inactive Color | `#4C1D95` (60% opacity) |
| Active Indicator | CTA green dot (`10px`, top-right of icon) |
| 位置 | `absolute bottom-0` |

### 5.5 UC 錢包標籤 (Wallet Badge)

| 屬性 | 值 |
|------|-----|
| Background | `#FDE047` |
| Border | `2px solid #4C1D95` |
| Border Radius | `9999px` (pill) |
| Shadow | `4px 4px 0px 0px #4C1D95` |
| Font | 14px, Bold |
| Icon | Lucide `coins`, 16px |

### 5.6 輸入框 (Input)

| 屬性 | 值 |
|------|-----|
| Padding | `12px 16px` |
| Border | `1px solid #E2E8F0` |
| Border Radius | `8px` |
| Font Size | `16px` |
| Focus Border | `#7C3AED` |
| Focus Ring | `0 0 0 3px rgba(124, 58, 237, 0.125)` |
| Transition | `border-color 200ms ease` |

### 5.7 Modal

| 屬性 | 值 |
|------|-----|
| Overlay | `rgba(0, 0, 0, 0.5)` + `backdrop-filter: blur(4px)` |
| Background | `#FFFFFF` |
| Border Radius | `16px` |
| Padding | `32px` |
| Max Width | `500px` |
| Width | `90%` |

---

## 6. 圖標系統 (Iconography)

| 項目 | 規範 |
|------|------|
| **Icon Set** | [Lucide Icons](https://lucide.dev/) |
| **Stroke Width** | 預設 (2px) |
| **常用尺寸** | 16px (inline)、24px (nav)、32px (category) |
| **顏色** | 跟隨父層文字色 |

### 常用 Icon 對照

| 場景 | Icon Name |
|------|-----------|
| 代買跑腿 | `coffee` |
| 課業輔導 | `book-open` |
| 生活互助 | `wrench` |
| 其他 | `more-horizontal` |
| 地點 | `map-pin` |
| 時間 | `clock` |
| 備註 | `message-square` |
| 接單 | `zap` |
| 發布 | `plus` |
| 錢包 | `coins` / `wallet` |
| 返回 | `arrow-left` |
| 首頁 | `home` |
| 任務大廳 | `layout-grid` |
| 個人 | `user` |

---

## 7. 動效規範 (Motion)

| 效果 | 屬性 | 時長 | Easing |
|------|------|------|--------|
| 卡片 hover | `translate(2px, 2px)` + shadow 縮小 | 200ms | `cubic-bezier(0.4, 0, 0.2, 1)` |
| 按鈕 active | `translate(4px, 4px)` + shadow 歸零 | 200ms | `cubic-bezier(0.4, 0, 0.2, 1)` |
| FAB icon hover | `rotate(90deg)` | 300ms | ease |
| 導航 hover | `color` transition | 200ms | ease |
| 分類滾動 | `scroll-snap-type: x mandatory` | — | — |

### 動效原則

1. **只用 translate，不用 scale** — 避免 layout shift
2. **Block shadow 配合位移** — hover 時 shadow 從 `4px` 縮到 `2px`，active 時歸 `0px`
3. **`prefers-reduced-motion`** — 所有動畫需尊重使用者偏好設定

---

## 8. 背景紋理 (Background Pattern)

```css
body {
  background-color: #f3e8ff;
  background-image: radial-gradient(#d8b4fe 1px, transparent 1px);
  background-size: 24px 24px;
}
```

- **用途**：頁面最外層背景（手機 mockup 外部）
- **效果**：淺紫色圓點矩陣，增加手工感
- **App 內部不使用此紋理**，App 內背景為純色 `#FAF5FF`

---

## 9. 頁面結構 (Page Layout)

### 任務大廳頁（主頁）

```
┌──────────────────────────┐
│ [Logo]         [50 UC 💰] │  ← Top Nav (sticky, 4px border-bottom)
├──────────────────────────┤
│ 早安，同學！               │  ← Hero 問候語 (Space Grotesk, 32px)
│ 今天想賺點什麼？            │
├──────────────────────────┤
│ [☕][📖][🔧][…]           │  ← 分類橫滑區 (scroll-snap)
├──────────────────────────┤
│ 任務大廳        查看全部 → │  ← 區塊標題
├──────────────────────────┤
│ ┌────────────────────┐   │
│ │ 展開任務卡片        │   │  ← 包含詳情 + CTA
│ └────────────────────┘   │
│ ┌────────────────────┐   │
│ │ 一般任務卡片        │   │  ← 摘要模式
│ └────────────────────┘   │
│ ┌────────────────────┐   │
│ │ 一般任務卡片        │   │
│ └────────────────────┘   │
│                    [＋]   │  ← FAB (bottom-right)
├──────────────────────────┤
│ 🏠  📋  💰  👤          │  ← Bottom Nav (4px border-top)
└──────────────────────────┘
```

---

## 10. 禁止事項 (Anti-Patterns)

| 禁止 | 原因 |
|------|------|
| 使用 Emoji 作為 Icon | 必須使用 Lucide SVG icons |
| 使用模糊陰影 (`box-shadow` blur) | 本方案用 block shadow（不模糊） |
| 使用漸層背景 | 一律平面實色 |
| `scale` transform 做 hover | 會造成 layout shift，只用 `translate` |
| 省略 `cursor: pointer` | 所有可點擊元素必須有 |
| 對比度低於 4.5:1 | 不符合 WCAG AA |
| 省略 transition | 所有狀態變化需 150-300ms 過渡 |
| 隱藏 focus state | 鍵盤導航必須可見 |

---

## 11. 響應式斷點 (Responsive)

| Breakpoint | Width | 用途 |
|------------|-------|------|
| Mobile | 375px | iPhone SE / 小螢幕 |
| Mobile L | 390px | **主要設計基準**（App mockup 寬度） |
| Tablet | 768px | iPad |
| Desktop | 1024px | 筆電 |
| Desktop L | 1440px | 大螢幕 |

---

## 12. 交付前檢查清單 (Pre-Delivery Checklist)

- [ ] 所有 Icon 使用 Lucide（非 Emoji）
- [ ] 所有可點擊元素有 `cursor: pointer`
- [ ] 所有邊框為 `2px solid #4C1D95`
- [ ] 陰影為 block shadow（非模糊）
- [ ] Hover / Active 使用 translate（非 scale）
- [ ] 文字對比度 ≥ 4.5:1
- [ ] 所有動畫 150-300ms
- [ ] Focus state 可見
- [ ] `prefers-reduced-motion` 已處理
- [ ] 無水平捲動（mobile）
- [ ] 字型載入：Space Grotesk + DM Sans
