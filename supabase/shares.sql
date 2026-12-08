-- Trang chia sẻ chỉ xem (link ?s=...) cho web Kế hoạch. Chạy một lần trong Supabase → SQL Editor.
create table if not exists public.shares (
  id          text primary key,
  owner       uuid not null default auth.uid() references auth.users(id) on delete cascade,
  kind        text not null default '',
  title       text not null default '',
  data        jsonb not null default '{}'::jsonb,
  updated_at  timestamptz not null default now()
);
alter table public.shares enable row level security;
grant select, insert, update, delete on table public.shares to authenticated;
drop policy if exists "shares_own" on public.shares;
create policy "shares_own" on public.shares for all to authenticated
  using (owner = auth.uid()) with check (owner = auth.uid());
-- Người xem không cần đăng nhập: chỉ đọc được đúng 1 trang khi biết mã link
create or replace function public.get_share(p_id text) returns jsonb
language sql stable security definer set search_path = public as $$
  select jsonb_build_object('kind', kind, 'title', title, 'data', data, 'updated_at', updated_at)
  from public.shares where id = p_id
$$;
revoke all on function public.get_share(text) from public;
grant execute on function public.get_share(text) to anon, authenticated;
notify pgrst, 'reload schema';
