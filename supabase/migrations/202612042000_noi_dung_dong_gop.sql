-- Ghi nội dung cho từng ô đóng góp (dg1..dg3)
alter table public.c1_confirm add column note text check (length(note) <= 200);

drop function public.c1_tick(text,text,boolean);
create function public.c1_tick(p_email text, p_code text, p_on boolean, p_note text default null) returns void
language plpgsql security definer set search_path to 'public' as $$
declare v_me text := lower(coalesce(auth.jwt()->>'email','')); v_to text := lower(p_email); v_note text := nullif(left(btrim(coalesce(p_note,'')),200),'');
begin
  if p_code is null or p_code not in ('gtcl','dg1','dg2','dg3') then raise exception 'SAI_MUC'; end if;
  if v_me = '' or v_me = v_to or not coalesce(can_manage(v_to), false) then raise exception 'KHONG_CO_QUYEN'; end if;
  if p_code <> 'gtcl' and not is_gdtt() then raise exception 'KHONG_CO_QUYEN'; end if;
  if not exists (select 1 from role_assignments where lower(email)=v_to and level='c1') then raise exception 'KHONG_PHAI_CAP_1'; end if;
  if p_on then
    insert into c1_confirm(email,code,by_email,note) values (v_to,p_code,v_me,v_note)
    on conflict (email,code) do update set note = coalesce(excluded.note, c1_confirm.note);
  else
    delete from c1_confirm where email=v_to and code=p_code;
  end if;
end $$;
revoke execute on function public.c1_tick(text,text,boolean,text) from public, anon;
grant execute on function public.c1_tick(text,text,boolean,text) to authenticated;

drop function public.c1_chuan();
create function public.c1_chuan() returns table(email text, full_name text, dept text, level text, ky text, rev int, sp1 int, sp2 int, sp3 int, kem int, gtcl boolean, dg int[], dgn jsonb)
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
    array(select right(c.code,1)::int from c1_confirm c where c.email=p.e and c.code like 'dg%' order by 1),
    coalesce((select jsonb_object_agg(right(c.code,1), c.note) from c1_confirm c where c.email=p.e and c.code like 'dg%' and c.note is not null), '{}'::jsonb)
  from p, k order by p.dept, p.full_name
$$;
revoke execute on function public.c1_chuan() from public, anon;
grant execute on function public.c1_chuan() to authenticated;
