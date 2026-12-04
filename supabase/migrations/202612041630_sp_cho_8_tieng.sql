-- Ô chưa đạt: nộp xong phải chờ 8 tiếng mới nộp lại được (thay cho 3 lần/ngày). Đổi số 8 thì đổi cả WAIT_H trong san-pham.html.
create or replace function public.sp_quiz_limit() returns trigger language plpgsql security definer set search_path to 'public' as $$
begin
  if coalesce(auth.role(),'') <> 'authenticated' then return new; end if;
  new.created_at := now();  -- không tin giờ máy người dùng
  perform pg_advisory_xact_lock(hashtext(new.email||'|'||new.item_key));
  if not exists (select 1 from sp_quiz_log where email=new.email and item_key=new.item_key and passed)
     and exists (select 1 from sp_quiz_log where email=new.email and item_key=new.item_key and created_at > now() - interval '8 hours') then
    raise exception 'HET_LUOT';
  end if;
  return new;
end $$;
