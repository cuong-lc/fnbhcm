-- Migration: center_progress_target
-- Thanh "Toàn trung tâm" (trang chủ) + report.html: target lấy từ dept_targets thay cho tổng chuẩn từng sale.
-- Ưu tiên dòng 'Trung tâm' của tháng, không có thì cộng các phòng, chưa đặt thì 0.
-- Doanh thu cộng mọi dòng revenues của tháng (gồm phần trực thuộc trung tâm), khớp tab Giám đốc Trung tâm.
create or replace function public.center_progress()
returns table(period text, rev numeric, prev_rev numeric, target numeric, members integer)
language sql stable security definer set search_path to 'public' as $function$
  with lp as (select max(period) p from revenues),
       pp as (select max(period) p from revenues where period < (select p from lp)),
       t as (select * from dept_targets where period = (select p from lp))
  select (select p from lp),
    coalesce((select sum(r.amount) from revenues r where r.period=(select p from lp)),0),
    coalesce((select sum(r.amount) from revenues r where r.period=(select p from pp)),0),
    coalesce((select t.target from t where t.dept='Trung tâm'),(select sum(t.target) from t),0),
    (select count(*)::int from role_assignments where dept like 'Phòng%');
$function$;
