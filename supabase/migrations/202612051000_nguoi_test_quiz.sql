-- Người test bộ quiz sản phẩm: làm lại không giới hạn, thấy đáp án + giải thích, được góp ý câu hỏi.
-- Người khác không góp ý được nữa. Test xong: delete from sp_testers where email='...';
create table public.sp_testers (email text primary key check (email = lower(email)), note text, added_at timestamptz not null default now());
alter table public.sp_testers enable row level security;
revoke all on public.sp_testers from anon, authenticated;
grant select on public.sp_testers to authenticated;
create policy spt_read on public.sp_testers for select to authenticated using (email = lower(auth.jwt()->>'email') or public.is_gdtt());
insert into public.sp_testers(email, note) values ('mintt2@sapo.vn', 'Test full bộ quiz, 05/12');

create or replace function public.sp_quiz_limit() returns trigger language plpgsql security definer set search_path to 'public' as $$
begin
  if coalesce(auth.role(),'') <> 'authenticated' then return new; end if;
  new.created_at := now();  -- không tin giờ máy người dùng
  if exists (select 1 from sp_testers where email=new.email) then return new; end if;
  perform pg_advisory_xact_lock(hashtext(new.email||'|'||new.item_key));
  if not exists (select 1 from sp_quiz_log where email=new.email and item_key=new.item_key and passed)
     and exists (select 1 from sp_quiz_log where email=new.email and item_key=new.item_key and created_at > now() - interval '8 hours') then
    raise exception 'HET_LUOT';
  end if;
  return new;
end $$;

drop policy spn_insert on public.sp_notes;
create policy spn_insert on public.sp_notes for insert to authenticated
  with check (email = lower(auth.jwt()->>'email') and exists (select 1 from public.sp_testers t where t.email = lower(auth.jwt()->>'email')));
drop policy spn_update on public.sp_notes;
create policy spn_update on public.sp_notes for update to authenticated
  using (email = lower(auth.jwt()->>'email'))
  with check (email = lower(auth.jwt()->>'email') and exists (select 1 from public.sp_testers t where t.email = lower(auth.jwt()->>'email')));
