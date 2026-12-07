-- Học Bá trung tâm: phần Kiến thức tự đếm số bài quiz Rành sản phẩm đã đạt (sp_quiz_log)
CREATE OR REPLACE FUNCTION public.center_badges()
 RETURNS TABLE(full_name text, item_key text, val numeric, email text)
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select coalesce(nullif(ra.full_name,''), a.email), 'chal_'||a.code||'_'||a.tier_index, a.value, lower(a.email)
  from public.badge_awards a left join public.role_assignments ra on lower(ra.email)=lower(a.email)
  where a.tier_index > 0 and a.code not in ('bachdia','kinhngu','hocba')
  union all
  select coalesce(nullif(max(ra.full_name),''), p.owner_email), 'chal_bachdia_1', count(*)::numeric, lower(p.owner_email)
  from public.places p join public.role_assignments ra on lower(ra.email)=lower(p.owner_email)
  where p.owner_email is not null and p.owner_email <> '' group by p.owner_email
  union all
  select coalesce(nullif(ra.full_name,''), w.full_name, lower(w.email)), 'chal_kinhngu_1_'||w.id, w.amount, lower(w.email)
  from public.whales w join public.role_assignments ra on lower(ra.email)=lower(w.email) and ra.dept like 'Phòng%'
  where w.status='da_duyet'
  union all
  select coalesce(nullif(max(ra.full_name),''), lower(q.email)), 'chal_hocba_1', count(distinct q.item_key)::numeric, lower(q.email)
  from public.sp_quiz_log q join public.role_assignments ra on lower(ra.email)=lower(q.email) and ra.dept like 'Phòng%'
  where q.passed group by lower(q.email);
$function$;
