-- Yoto 卡片庫：多人清單資料表設定
-- 用法：Supabase Dashboard → SQL Editor → New query → 貼上全份 → Run
-- 可重複執行（唔會刪走已有清單資料）。
--
-- 每行代表一位用戶對一張卡嘅一個標記：
--   status = 'owned'（已買）或 'wanted'（想買），playlist = ''；
--   或 status = ''，playlist = 自訂 Playlist 名（同一張卡可入多個 Playlist）。

create table if not exists public.user_lists (
  id bigint generated always as identity primary key,
  user_id uuid not null references auth.users (id) on delete cascade,
  card_name text not null check (char_length(card_name) between 1 and 300),
  status text not null default '' check (status in ('', 'owned', 'wanted')),
  playlist text not null default '' check (char_length(playlist) <= 80),
  created_at timestamptz not null default now(),
  check (status <> '' or playlist <> ''),
  unique (user_id, card_name, status, playlist)
);

create index if not exists user_lists_user_id_idx
  on public.user_lists (user_id);

alter table public.user_lists enable row level security;

-- 只准登入用戶讀寫自己嘅行；未登入（anon）完全無權限。
revoke all on table public.user_lists from anon;
grant select, insert, update, delete on table public.user_lists to authenticated;
grant usage, select on sequence public.user_lists_id_seq to authenticated;

drop policy if exists "user_lists_select_own" on public.user_lists;
create policy "user_lists_select_own"
  on public.user_lists for select
  to authenticated
  using (auth.uid() = user_id);

drop policy if exists "user_lists_insert_own" on public.user_lists;
create policy "user_lists_insert_own"
  on public.user_lists for insert
  to authenticated
  with check (auth.uid() = user_id);

drop policy if exists "user_lists_update_own" on public.user_lists;
create policy "user_lists_update_own"
  on public.user_lists for update
  to authenticated
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

drop policy if exists "user_lists_delete_own" on public.user_lists;
create policy "user_lists_delete_own"
  on public.user_lists for delete
  to authenticated
  using (auth.uid() = user_id);

-- ===== 新增卡（custom_cards）=====
-- 管理員喺網站「＋ 新增卡」加嘅卡存喺呢度，網站載入時合併顯示。
-- 所有人可讀（未登入都睇到）；只准 GitHub 用戶名 littleearsstoryhouse 寫入/修改/刪除。
-- 限制：用登入 token 入面嘅 GitHub user_name 檢查；如果改咗 GitHub 用戶名，
-- 要同步改下面政策入面嘅名。Google 登入無 user_name，所以寫唔到。

create table if not exists public.custom_cards (
  id bigint generated always as identity primary key,
  name text not null unique check (char_length(name) between 1 and 300),
  data jsonb not null default '{}'::jsonb,
  created_by uuid references auth.users (id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table public.custom_cards enable row level security;

grant select on table public.custom_cards to anon, authenticated;
grant insert, update, delete on table public.custom_cards to authenticated;
grant usage, select on sequence public.custom_cards_id_seq to authenticated;

drop policy if exists "custom_cards_select_all" on public.custom_cards;
create policy "custom_cards_select_all"
  on public.custom_cards for select
  to anon, authenticated
  using (true);

drop policy if exists "custom_cards_insert_owner" on public.custom_cards;
create policy "custom_cards_insert_owner"
  on public.custom_cards for insert
  to authenticated
  with check (
    (auth.jwt() -> 'app_metadata' ->> 'provider') = 'github'
    and lower(coalesce(
      auth.jwt() -> 'user_metadata' ->> 'user_name',
      auth.jwt() -> 'user_metadata' ->> 'preferred_username',
      ''
    )) = 'littleearsstoryhouse'
  );

drop policy if exists "custom_cards_update_owner" on public.custom_cards;
create policy "custom_cards_update_owner"
  on public.custom_cards for update
  to authenticated
  using (
    (auth.jwt() -> 'app_metadata' ->> 'provider') = 'github'
    and lower(coalesce(
      auth.jwt() -> 'user_metadata' ->> 'user_name',
      auth.jwt() -> 'user_metadata' ->> 'preferred_username',
      ''
    )) = 'littleearsstoryhouse'
  )
  with check (
    (auth.jwt() -> 'app_metadata' ->> 'provider') = 'github'
    and lower(coalesce(
      auth.jwt() -> 'user_metadata' ->> 'user_name',
      auth.jwt() -> 'user_metadata' ->> 'preferred_username',
      ''
    )) = 'littleearsstoryhouse'
  );

drop policy if exists "custom_cards_delete_owner" on public.custom_cards;
create policy "custom_cards_delete_owner"
  on public.custom_cards for delete
  to authenticated
  using (
    (auth.jwt() -> 'app_metadata' ->> 'provider') = 'github'
    and lower(coalesce(
      auth.jwt() -> 'user_metadata' ->> 'user_name',
      auth.jwt() -> 'user_metadata' ->> 'preferred_username',
      ''
    )) = 'littleearsstoryhouse'
  );
