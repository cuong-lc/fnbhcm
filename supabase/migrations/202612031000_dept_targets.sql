-- Migration: dept_targets
-- Mục tiêu doanh thu từng phòng theo tháng (nguồn duy nhất cho dashboard + Top phòng).
-- Đầu tháng: insert thêm dòng cho period mới, không phải sửa code.
create table if not exists public.dept_targets (
  period text not null check (period ~ '^\d{4}-\d{2}$'),
  dept text not null,
  target numeric not null check (target > 0),
  updated_at timestamptz not null default now(),
  primary key (period, dept)
);
alter table public.dept_targets enable row level security;
create policy dept_targets_read on public.dept_targets for select to authenticated using (true);
create policy dept_targets_write on public.dept_targets for all to authenticated using (public.is_gdtt()) with check (public.is_gdtt());

insert into public.dept_targets(period,dept,target) values
('2026-11','Phòng FNB 1 HCM',600000000),('2026-11','Phòng FNB 2 HCM',550000000),('2026-11','Phòng FNB 3 HCM',580000000),
('2026-11','Phòng FNB 4 HCM',370000000),('2026-11','Phòng FNB 5 HCM',450000000),('2026-11','Phòng FNB 9 HCM',150000000),
('2026-12','Phòng FNB 1 HCM',650000000),('2026-12','Phòng FNB 2 HCM',550000000),('2026-12','Phòng FNB 3 HCM',600000000),
('2026-12','Phòng FNB 4 HCM',300000000),('2026-12','Phòng FNB 5 HCM',550000000)
on conflict (period,dept) do update set target=excluded.target, updated_at=now();

-- Lịch sáng ghi leaderboard_daily kiểu nào thì target/pct/rank của Top phòng cũng lấy theo dept_targets.
create or replace function public.lb_apply_targets()
returns trigger language plpgsql security definer set search_path = public as $$
begin
  with l as (
    select b.id, t.target tg, round(b.value / t.target * 100, 1) pc,
      row_number() over (partition by b.snap_date order by b.value / t.target desc nulls last, b.value desc) rk
    from leaderboard_daily b
    left join dept_targets t on t.period = to_char(b.snap_date,'YYYY-MM') and t.dept = 'Phòng ' || b.name || ' HCM'
    where b.kind = 'phong' and b.snap_date in (select snap_date from new_rows where kind = 'phong')
      and exists (select 1 from dept_targets x where x.period = to_char(b.snap_date,'YYYY-MM'))
  )
  update leaderboard_daily b set target = l.tg, pct = l.pc, rank = l.rk from l where b.id = l.id;
  return null;
end $$;
revoke all on function public.lb_apply_targets() from public, anon, authenticated;
drop trigger if exists trg_lb_targets on public.leaderboard_daily;
create trigger trg_lb_targets after insert on public.leaderboard_daily
  referencing new table as new_rows for each statement execute function public.lb_apply_targets();

-- Sửa các snapshot tháng 12 đã ghi theo mục tiêu tháng 11
with l as (
  select b.id, t.target tg, round(b.value/t.target*100,1) pc,
    row_number() over (partition by b.snap_date order by b.value/t.target desc nulls last, b.value desc) rk
  from public.leaderboard_daily b
  left join public.dept_targets t on t.period='2026-12' and t.dept='Phòng '||b.name||' HCM'
  where b.kind='phong' and b.snap_date between '2026-12-01' and '2026-12-31')
update public.leaderboard_daily b set target=l.tg, pct=l.pc, rank=l.rk from l where b.id=l.id;
