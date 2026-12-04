-- Trang san-pham.html: 3 chặng Hiểu / Làm được / Tư vấn được.
-- TÁCH HẲN khỏi quiz_review_log (bảng đó là đợt soát đề, không phải kết quả học).

-- Chặng 1: mỗi lần nộp bài = 1 dòng
create table if not exists public.sp_quiz_log (
  id bigint generated always as identity primary key,
  email text not null default lower(auth.jwt()->>'email') check (email = lower(email)),
  name text check (length(name) <= 120),
  item_key text not null check (length(item_key) <= 40),
  right_n integer not null check (right_n >= 0),
  total integer not null check (total between 4 and 20),
  passed boolean generated always as (right_n = total) stored,
  wrong integer[] not null default '{}' check (cardinality(wrong) <= 20),  -- vị trí các câu sai trong ô
  created_at timestamptz not null default now(),
  check (right_n + cardinality(wrong) = total)
);
create index if not exists sp_quiz_log_email on public.sp_quiz_log(email, item_key);
alter table public.sp_quiz_log enable row level security;
create policy spq_read on public.sp_quiz_log for select to authenticated using (public.can_view(email));
create policy spq_insert on public.sp_quiz_log for insert to authenticated with check (email = lower(auth.jwt()->>'email'));
create policy spq_delete on public.sp_quiz_log for delete to authenticated using (public.is_gdtt());

-- Chặng 2 và 3: trưởng phòng xác nhận, không ai tự xác nhận cho mình
create table if not exists public.sp_confirm (
  email text not null check (email = lower(email)),
  stage smallint not null check (stage in (2,3)),
  code text not null check (length(code) <= 40),
  passed boolean not null,
  marks integer[] not null default '{}' check (cardinality(marks) <= 20),  -- vị trí các tiêu chí đạt
  note text check (length(note) <= 1000),
  by_email text not null default lower(auth.jwt()->>'email'),
  by_name text check (length(by_name) <= 120),
  updated_at timestamptz not null default now(),
  primary key (email, stage, code)
);
alter table public.sp_confirm enable row level security;
create policy spc_read on public.sp_confirm for select to authenticated using (public.can_view(email));
create policy spc_insert on public.sp_confirm for insert to authenticated
  with check (public.can_manage(email) and email <> lower(auth.jwt()->>'email') and by_email = lower(auth.jwt()->>'email'));
create policy spc_update on public.sp_confirm for update to authenticated
  using (public.can_manage(email) and email <> lower(auth.jwt()->>'email'))
  with check (public.can_manage(email) and email <> lower(auth.jwt()->>'email') and by_email = lower(auth.jwt()->>'email'));
create policy spc_delete on public.sp_confirm for delete to authenticated
  using (public.can_manage(email) and email <> lower(auth.jwt()->>'email'));

-- Góp ý sửa câu hỏi: mỗi người 1 góp ý / câu
create table if not exists public.sp_notes (
  item_key text not null check (length(item_key) <= 40),
  q_idx integer not null check (q_idx between 0 and 200),
  email text not null default lower(auth.jwt()->>'email'),
  author text check (length(author) <= 120),
  content text not null check (length(content) between 1 and 2000),
  updated_at timestamptz not null default now(),
  primary key (item_key, q_idx, email)
);
alter table public.sp_notes enable row level security;
create policy spn_read on public.sp_notes for select to authenticated using (true);
create policy spn_insert on public.sp_notes for insert to authenticated with check (email = lower(auth.jwt()->>'email'));
create policy spn_update on public.sp_notes for update to authenticated
  using (email = lower(auth.jwt()->>'email')) with check (email = lower(auth.jwt()->>'email'));
create policy spn_delete on public.sp_notes for delete to authenticated
  using (email = lower(auth.jwt()->>'email') or public.is_gdtt());
