# GitHub Pages 部署指南

這個 repo 同時部署兩個前端到 GitHub Pages：

| 路徑 | 來源 | 備註 |
| --- | --- | --- |
| `/` | `.github/pages/index.html` | 入口 landing page |
| `/admin/` | `admin-web/` (Vite + React) | 用 HashRouter，路由全走 `#/...` |
| `/app/` | `FlutterProject/UniEarn/` (Flutter web) | build 時 base-href 自動帶 repo 名 |

## 第一次設定

1. 在 GitHub 上建好 repo，例如 `your-name/UniEarn`，把本機 push 上去：
   ```bash
   git init
   git add -A
   git commit -m "initial"
   git branch -M main
   git remote add origin git@github.com:your-name/UniEarn.git
   git push -u origin main
   ```

2. GitHub repo → **Settings → Pages**：
   - *Build and deployment* → **Source: GitHub Actions**

3. push 到 `main` 會自動觸發 `.github/workflows/deploy.yml`。
   建好後網址：`https://<your-name>.github.io/<repo-name>/`。

## 本地驗證

```bash
# admin-web
cd admin-web && npm ci && npm run build && npm run preview

# Flutter web（取代 <repo> 為你的 repo 名稱做測試）
cd FlutterProject/UniEarn
flutter pub get
flutter build web --release --base-href /UniEarn/app/
# 可用任何靜態伺服器試跑 build/web/
```

## 重要限制

- **沒有真後端**：admin-web 未設 `VITE_API_BASE_URL` 時走 in-memory mock。
  要接真 API 需把環境變數在 workflow 中注入，或改用 Vercel/Netlify/Render。
- **Flutter web 不支援的功能**：
  - `flutter_local_notifications`：已在 `LocalPush.show()` 加 `kIsWeb` 回傳。
  - `mobile_scanner`：web 有支援但需 HTTPS + 相機權限；GH Pages 是 HTTPS，沒問題。
  - `image_picker`：web 可用但只能選檔，不能拍照。
- **SPA refresh 404**：admin-web 已改 HashRouter 避免此問題；Flutter web 自帶 hash 策略。

## 自訂 domain

若要綁自訂網域，在 `.github/pages/` 放一個 `CNAME` 檔，內容為網域名稱，
並把工作流的 "Assemble site" 步驟加上 `cp .github/pages/CNAME site/`。
