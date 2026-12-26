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
