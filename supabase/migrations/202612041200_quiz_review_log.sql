-- Migration: quiz_review_log (thay cho quiz_review_shared, bản đó CHƯA TỪNG chạy trên DB)
-- Mỗi lần nộp bài = 1 dòng, để biết phòng nào xong, ai làm, đúng ngay lần đầu hay phải làm lại.
-- KHÔNG dùng lại tên quiz_review_items / quiz_review_feedback: tab cũ đang mở mà đọc được bảng trống sẽ xoá kết quả lưu ở máy.
create table if not exists public.quiz_review_log (
  id bigint generated always as identity primary key,
  item_key text not null check (length(item_key) <= 40),
  dept text not null,
  email text not null default lower(auth.jwt()->>'email'),
  name text check (length(name) <= 120),
  by_dept text,
  right_n integer check (right_n >= 0),
  total integer check (total > 0),
  passed boolean not null default false,
  tries integer not null default 1 check (tries between 1 and 500),  -- >1 khi gộp các lần làm cũ lưu ở máy
  src text not null default 'web' check (src in ('web','local')),
  created_at timestamptz not null default now()
);
create index if not exists quiz_review_log_item on public.quiz_review_log(item_key);
alter table public.quiz_review_log enable row level security;
create policy qrl_read on public.quiz_review_log for select to authenticated using (true);
create policy qrl_insert on public.quiz_review_log for insert to authenticated with check (email = lower(auth.jwt()->>'email'));
create policy qrl_delete on public.quiz_review_log for delete to authenticated using (public.is_gdtt());

-- Góp ý: mỗi người 1 góp ý / câu, không ghi đè của nhau
create table if not exists public.quiz_review_notes (
  item_key text not null check (length(item_key) <= 40),
  q_idx integer not null,
  email text not null default lower(auth.jwt()->>'email'),
  dept text not null,
  author text check (length(author) <= 120),
  content text not null check (length(content) <= 4000),
  updated_at timestamptz not null default now(),
  primary key (item_key, q_idx, email)
);
alter table public.quiz_review_notes enable row level security;
create policy qrn_read on public.quiz_review_notes for select to authenticated using (true);
create policy qrn_insert on public.quiz_review_notes for insert to authenticated with check (email = lower(auth.jwt()->>'email'));
create policy qrn_update on public.quiz_review_notes for update to authenticated
  using (email = lower(auth.jwt()->>'email')) with check (email = lower(auth.jwt()->>'email'));
create policy qrn_delete on public.quiz_review_notes for delete to authenticated
  using (email = lower(auth.jwt()->>'email') or public.is_gdtt());
