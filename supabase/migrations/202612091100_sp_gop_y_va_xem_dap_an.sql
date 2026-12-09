-- Rành sản phẩm: mở góp ý cho mọi người; mỗi người 1 lượt xem đáp án câu sai mỗi ngày (giờ VN)
drop policy if exists spn_insert on public.sp_notes;
create policy spn_insert on public.sp_notes for insert
  with check (email = lower(auth.jwt() ->> 'email'));
drop policy if exists spn_update on public.sp_notes;
create policy spn_update on public.sp_notes for update
  using (email = lower(auth.jwt() ->> 'email'))
  with check (email = lower(auth.jwt() ->> 'email'));

create table if not exists public.sp_reveals (
  id bigint generated always as identity primary key,
  email text not null,
  item_key text not null,
  day date not null default ((now() at time zone 'Asia/Ho_Chi_Minh')::date),
  created_at timestamptz not null default now(),
  unique (email, day)
);
alter table public.sp_reveals enable row level security;
drop policy if exists spr_read on public.sp_reveals;
create policy spr_read on public.sp_reveals for select using (can_view(email));
drop policy if exists spr_insert on public.sp_reveals;
create policy spr_insert on public.sp_reveals for insert
  with check (email = lower(auth.jwt() ->> 'email') and day = ((now() at time zone 'Asia/Ho_Chi_Minh')::date));
