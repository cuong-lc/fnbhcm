-- Migration: quiz_review_shared
-- Lưu tiến độ review & góp ý 240 câu Sản phẩm Cấp 1 theo 5 phòng (FNB 1..5 HCM)

create table if not exists public.quiz_review_items (
  item_key text primary key,
  dept text not null,
  passed boolean default false not null,
  passed_by text,
  passed_at timestamptz,
  attempts integer default 0 not null,
  updated_at timestamptz default now() not null
);

alter table public.quiz_review_items enable row level security;

drop policy if exists "qr_items_select_auth" on public.quiz_review_items;
create policy "qr_items_select_auth"
  on public.quiz_review_items
  for select
  to authenticated
  using (true);

drop policy if exists "qr_items_insert_auth" on public.quiz_review_items;
create policy "qr_items_insert_auth"
  on public.quiz_review_items
  for insert
  to authenticated
  with check (true);

drop policy if exists "qr_items_update_auth" on public.quiz_review_items;
create policy "qr_items_update_auth"
  on public.quiz_review_items
  for update
  to authenticated
  using (true)
  with check (true);

drop policy if exists "qr_items_delete_gdtt" on public.quiz_review_items;
create policy "qr_items_delete_gdtt"
  on public.quiz_review_items
  for delete
  to authenticated
  using (public.is_gdtt());

create table if not exists public.quiz_review_feedback (
  item_key text not null,
  q_idx integer not null,
  dept text not null,
  author text,
  content text not null,
  updated_at timestamptz default now() not null,
  primary key (item_key, q_idx)
);

alter table public.quiz_review_feedback enable row level security;

drop policy if exists "qr_fb_select_auth" on public.quiz_review_feedback;
create policy "qr_fb_select_auth"
  on public.quiz_review_feedback
  for select
  to authenticated
  using (true);

drop policy if exists "qr_fb_insert_auth" on public.quiz_review_feedback;
create policy "qr_fb_insert_auth"
  on public.quiz_review_feedback
  for insert
  to authenticated
  with check (true);

drop policy if exists "qr_fb_update_auth" on public.quiz_review_feedback;
create policy "qr_fb_update_auth"
  on public.quiz_review_feedback
  for update
  to authenticated
  using (true)
  with check (true);

drop policy if exists "qr_fb_delete_auth" on public.quiz_review_feedback;
create policy "qr_fb_delete_auth"
  on public.quiz_review_feedback
  for delete
  to authenticated
  using (true);
