# Yoto 卡片庫

GitHub Pages 網站：index.html 係卡片庫（2,427 張），每日自動更新。

## 開 GitHub Pages
Repo Settings → Pages → Build and deployment → Source: Deploy from a branch → Branch: main / (root) → Save。
網址：https://littleearsstoryhouse.github.io/yoto-card-library/

## GitHub 登入 + 多人清單（未啟用）
GitHub Pages 係靜態網站，要多人登入同各自儲存已買/想買/Playlist，需要免費外部服務 Supabase：
1. 去 supabase.com 用 GitHub 帳戶開免費項目。
2. Supabase Dashboard → Authentication → Providers → GitHub：啟用，按指示喺 GitHub Settings → Developer settings → OAuth Apps 開 OAuth App，callback URL 用 Supabase 俾嗰條。
3. 喺 Supabase 建資料表 user_lists（user_id、card_name、status 已買/想買、playlist 名稱），開 Row Level Security，只准用戶讀寫自己嘅行。
4. 將 Supabase 項目嘅 Project URL 同 anon public key（公開設定，唔係 secret）俾管理員填入 index.html 嘅 YOTO_AUTH_CONFIG。
唔好將 service_role secret key 放上網站或俾任何人。
