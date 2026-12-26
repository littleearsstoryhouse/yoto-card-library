# Yoto 卡片庫

GitHub Pages 網站：https://littleearsstoryhouse.github.io/yoto-card-library/
`index.html` 係卡片庫（2,427 張），每日自動更新。

## GitHub Pages
Repo Settings → Pages → Build and deployment → Source: Deploy from a branch → Branch: main / (root) → Save。（已開好）

## GitHub 登入 + 多人清單（Supabase）
網站已實作 Supabase JS GitHub OAuth 登入／登出；登入後每張卡可標「已買／想買」、加入自訂名 Playlist，「我嘅清單」可按已買／想買／Playlist 篩選。每位用戶嘅清單分開儲存，Row Level Security 只准用戶讀寫自己嘅行。

Supabase 項目：https://zsztyzmbdjwldkidlnkj.supabase.co（GitHub provider 已啟用）

啟用仲差以下步驟（管理員做）：
1. **建資料表**：Supabase Dashboard → SQL Editor → New query → 貼上 `supabase-setup.sql` 全份 → Run。（可重複執行，唔會刪已有資料）
2. ~~填 anon public key~~：已填入 `index.html` 嘅 `YOTO_AUTH_CONFIG.supabaseAnonKey`（公開 publishable key）。唔好將 `service_role` secret key 放上網站或俾任何人。
3. **登入跳轉網址**：Supabase Dashboard → Authentication → URL Configuration → Site URL 同 Redirect URLs 加入 `https://littleearsstoryhouse.github.io/yoto-card-library/`。

anon key 已填，登入掣已啟用；但未執行上面 SQL 同未加跳轉網址之前，登入／清單儲存未必成功。
