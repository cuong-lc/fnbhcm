-- Migration: center_target
-- Mục tiêu cả trung tâm nằm chung bảng dept_targets, dept = 'Trung tâm'.
-- Tháng không có dòng này thì dashboard cộng mục tiêu các phòng.
insert into public.dept_targets(period,dept,target) values ('2026-12','Trung tâm',2725000000)
on conflict (period,dept) do update set target=excluded.target, updated_at=now();
