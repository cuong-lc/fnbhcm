-- Chặn gắn cờ trùng trên Bản đồ KH (places)
-- Trùng = cách nhau < 50m VÀ tên giống nhau (sau khi bỏ dấu, bỏ tiền tố chung như "Hộ kinh doanh", "Quán", "Tiệm").
-- Cùng người: báo đã gắn rồi. Người khác: quán thuộc về người gắn trước.
-- Lỗi trả về dạng: TRUNG_DIEM|<tên quán cũ>|<người gắn>|<dd/mm/yyyy>|<1 nếu là chính mình>

create or replace function public.place_norm(p text)
returns text
language sql
immutable
set search_path = public
as $$
  select regexp_replace(
           regexp_replace(
             translate(lower(coalesce(p,'')),
               'àáạảãâầấậẩẫăằắặẳẵèéẹẻẽêềếệểễìíịỉĩòóọỏõôồốộổỗơờớợởỡùúụủũưừứựửữỳýỵỷỹđ',
               'aaaaaaaaaaaaaaaaaeeeeeeeeeeeiiiiiooooooooooooooooouuuuuuuuuuuyyyyyd'),
             '^\s*((ho kinh doanh|hkd|quan an|quan|tiem|cua hang|nha hang|com tam|bun bo|pho|ca phe|cafe|coffee|tra sua|oc|lau)\s+)+', ''),
           '[^a-z0-9]', '', 'g')
$$;

create or replace function public.place_same_name(a text, b text)
returns boolean
language sql
immutable
set search_path = public
as $$
  select case
    when length(public.place_norm(a)) < 3 or length(public.place_norm(b)) < 3 then public.place_norm(a) = public.place_norm(b)
    else public.place_norm(a) = public.place_norm(b)
      or (length(public.place_norm(a)) >= 4 and position(public.place_norm(a) in public.place_norm(b)) > 0)
      or (length(public.place_norm(b)) >= 4 and position(public.place_norm(b) in public.place_norm(a)) > 0)
      or (length(public.place_norm(a)) >= 8 and length(public.place_norm(b)) >= 8
          and left(public.place_norm(a), 8) = left(public.place_norm(b), 8))
  end
$$;

create or replace function public.trg_place_no_dup()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  d record;
  who text;
begin
  if new.lat is null or new.lng is null then return new; end if;
  if tg_op = 'UPDATE' and new.name is not distinct from old.name
     and new.lat = old.lat and new.lng = old.lng then
    return new;
  end if;

  select p.id, p.name, p.owner_email, p.created_at into d
    from places p
   where p.id <> new.id
     and p.lat between new.lat - 0.0005 and new.lat + 0.0005
     and p.lng between new.lng - 0.0005 and new.lng + 0.0005
     and sqrt(power((p.lat - new.lat) * 111320, 2)
            + power((p.lng - new.lng) * 111320 * cos(radians(new.lat)), 2)) < 50
     and public.place_same_name(p.name, new.name)
   order by p.created_at
   limit 1;

  if d.id is not null then
    select full_name into who from role_assignments where lower(email) = lower(d.owner_email);
    raise exception 'TRUNG_DIEM|%|%|%|%',
      d.name,
      coalesce(who, d.owner_email, '?'),
      to_char(d.created_at at time zone 'Asia/Ho_Chi_Minh', 'DD/MM/YYYY'),
      case when lower(d.owner_email) = lower(coalesce(new.owner_email, '')) then 1 else 0 end;
  end if;
  return new;
end;
$$;

drop trigger if exists place_no_dup on public.places;
create trigger place_no_dup
  before insert or update of name, lat, lng on public.places
  for each row execute function public.trg_place_no_dup();
