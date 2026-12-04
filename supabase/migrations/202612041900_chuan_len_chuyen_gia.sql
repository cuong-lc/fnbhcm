-- Chuẩn lên Chuyên gia (thay 3 nhóm năng lực tự tích, điều kiện lên cấp và KPI ở Cấp 1)
-- gtcl: không vi phạm nội quy và áp dụng tốt GTCL (trưởng phòng hoặc GĐTT tick). dg1..dg3: đóng góp hạng mục khác (chỉ GĐTT tick).
create table public.c1_confirm (
  email text not null check (email = lower(email)),
  code text not null check (code in ('gtcl','dg1','dg2','dg3')),
  by_email text not null,
  at timestamptz not null default now(),
  primary key (email, code)
);
alter table public.c1_confirm enable row level security;
revoke all on public.c1_confirm from anon, authenticated;
grant select on public.c1_confirm to authenticated;
create policy c1c_read on public.c1_confirm for select to authenticated using (public.can_view(email));

-- Đường ghi duy nhất
create function public.c1_tick(p_email text, p_code text, p_on boolean) returns void
language plpgsql security definer set search_path to 'public' as $$
declare v_me text := lower(coalesce(auth.jwt()->>'email','')); v_to text := lower(p_email);
begin
  if p_code is null or p_code not in ('gtcl','dg1','dg2','dg3') then raise exception 'SAI_MUC'; end if;
  if v_me = '' or v_me = v_to or not coalesce(can_manage(v_to), false) then raise exception 'KHONG_CO_QUYEN'; end if;
  if p_code <> 'gtcl' and not is_gdtt() then raise exception 'KHONG_CO_QUYEN'; end if;
  if not exists (select 1 from role_assignments where lower(email)=v_to and level='c1') then raise exception 'KHONG_PHAI_CAP_1'; end if;
  if p_on then
    insert into c1_confirm(email,code,by_email) values (v_to,p_code,v_me) on conflict do nothing;
  else
    delete from c1_confirm where email=v_to and code=p_code;
  end if;
end $$;
revoke execute on function public.c1_tick(text,text,boolean) from public, anon;
grant execute on function public.c1_tick(text,text,boolean) to authenticated;

-- Số đạt từng chuẩn của những người mình được xem.
-- rev: số tháng liền đạt chuẩn doanh thu, đếm lùi từ tháng đã chốt gần nhất (ky), tối đa 3.
create function public.c1_chuan() returns table(email text, full_name text, dept text, level text, ky text, rev int, sp1 int, sp2 int, sp3 int, kem int, gtcl boolean, dg int[])
language sql stable security definer set search_path to 'public' as $$
  with k as (select max(period) ky from revenues where period < to_char(now() at time zone 'Asia/Ho_Chi_Minh','YYYY-MM')),
  p as (select lower(r.email) e, r.full_name, r.dept, r.level, r.joined from role_assignments r where r.dept like 'Phòng%' and can_view(r.email)),
  m as (select p.e, n, coalesce((select sum(v.amount) from revenues v where lower(v.email)=p.e and v.period=t.per),0) >= chuan_of(p.joined, t.per) ok
        from p, k, generate_series(0,2) n, lateral (select to_char(to_date(k.ky||'-01','YYYY-MM-DD') - make_interval(months=>n),'YYYY-MM') per) t)
  select p.e, p.full_name, p.dept, p.level, k.ky,
    coalesce((select min(m.n) from m where m.e=p.e and not m.ok), 3)::int,
    (select count(*) from progress g where lower(g.email)=p.e and g.done and g.item_key like 'clf\_c1\_ck\_sp\_%')::int,
    (select count(*) from sp_confirm s where s.email=p.e and s.passed and s.stage=2)::int,
    (select count(*) from sp_confirm s where s.email=p.e and s.passed and s.stage=3)::int,
    (select count(*) from mentorships t where lower(t.mentor_email)=p.e and t.status ilike '%chính thức%')::int,
    exists(select 1 from c1_confirm c where c.email=p.e and c.code='gtcl'),
    array(select right(c.code,1)::int from c1_confirm c where c.email=p.e and c.code like 'dg%' order by 1)
  from p, k order by p.dept, p.full_name
$$;
revoke execute on function public.c1_chuan() from public, anon;
grant execute on function public.c1_chuan() to authenticated;
