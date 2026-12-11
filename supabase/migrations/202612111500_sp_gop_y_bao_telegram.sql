-- Góp ý câu hỏi Rành sản phẩm: báo Telegram cho GĐTT khi có góp ý mới hoặc sửa nội dung
alter table public.sp_notes add column if not exists notified boolean not null default false;
update public.sp_notes set notified = true;  -- góp ý cũ không bắn lại

create or replace function public.sp_note_reset() returns trigger
language plpgsql set search_path = public as $$
begin
  if new.content is distinct from old.content then new.notified := false; end if;
  return new;
end $$;

create or replace function public.sp_note_notify() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  perform net.http_post(url := 'https://nqvexaqcdjyqekryrjtx.supabase.co/functions/v1/notify-spnote',
    body := jsonb_build_object('item_key', new.item_key, 'q_idx', new.q_idx, 'email', new.email),
    headers := '{"Content-Type":"application/json"}'::jsonb, timeout_milliseconds := 20000);
  return new;
exception when others then return new;
end $$;

drop trigger if exists trg_sp_note_reset on public.sp_notes;
create trigger trg_sp_note_reset before update on public.sp_notes
  for each row execute function public.sp_note_reset();
drop trigger if exists trg_sp_note_notify on public.sp_notes;
create trigger trg_sp_note_notify after insert or update of content on public.sp_notes
  for each row execute function public.sp_note_notify();
