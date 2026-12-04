-- Mỗi ô chưa đạt chỉ được nộp 3 lần một ngày (giờ Việt Nam). Đạt rồi thì ôn lại thoải mái. Đổi số 3 thì đổi cả MAX_DAY trong san-pham.html.
create or replace function public.sp_quiz_limit() returns trigger language plpgsql security definer set search_path to 'public' as $$
begin
  if coalesce(auth.role(),'') <> 'authenticated' then return new; end if;
  new.created_at := now();  -- không tin giờ máy người dùng
  perform pg_advisory_xact_lock(hashtext(new.email||'|'||new.item_key));
  if not exists (select 1 from sp_quiz_log where email=new.email and item_key=new.item_key and passed)
     and (select count(*) from sp_quiz_log where email=new.email and item_key=new.item_key
          and created_at >= date_trunc('day', now() at time zone 'Asia/Ho_Chi_Minh') at time zone 'Asia/Ho_Chi_Minh') >= 3 then
    raise exception 'HET_LUOT';
  end if;
  return new;
end $$;
revoke execute on function public.sp_quiz_limit() from public, anon, authenticated;
create trigger sp_quiz_limit before insert on public.sp_quiz_log for each row execute function public.sp_quiz_limit();
