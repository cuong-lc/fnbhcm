-- Bỏ nhóm "App bán hàng" (4 mục tự tích) khỏi Cấp 1: kiến thức đã nằm trong 77 ô Rành sản phẩm.
create table public.bak_app_ban_hang_20261204 as
  select 'progress'::text src, to_jsonb(p) row from public.progress p where p.item_key like 'clf\_c1\_ck\_1\_1\_%'
  union all select 'checklist_catalog', to_jsonb(c) from public.checklist_catalog c where c.item_key like 'clf\_c1\_ck\_1\_1\_%'
  union all select 'checklist_items', to_jsonb(i) from public.checklist_items i where i.id in ('NV047','NV048','NV049','NV050') and i.category='App bán hàng';
alter table public.bak_app_ban_hang_20261204 enable row level security;
revoke all on public.bak_app_ban_hang_20261204 from anon, authenticated;

delete from public.progress where item_key like 'clf\_c1\_ck\_1\_1\_%';
delete from public.checklist_catalog where item_key like 'clf\_c1\_ck\_1\_1\_%';
delete from public.checklist_items where id in ('NV047','NV048','NV049','NV050') and category='App bán hàng';

-- Máy còn bản cũ trong bộ nhớ đệm có bấm cũng không ghi lại
create or replace function public.progress_guard_sp() returns trigger language plpgsql set search_path to 'public' as $$
begin
  if current_user in ('authenticated','anon') then
    if new.item_key like 'clf\_c1\_ck\_0\_%' or new.item_key like 'clf\_c1\_ck\_sp\_%' or new.item_key like 'clf\_c1\_ck\_1\_1\_%' then return null; end if;
    if tg_op='UPDATE' and old.item_key like 'clf\_c1\_ck\_sp\_%' then return null; end if;
  end if;
  return new;
end $$;
