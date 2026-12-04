-- Gắn trang Rành sản phẩm vào Cấp 1: bỏ 39 tick tay phần Sản phẩm, 77 ô sáng theo quiz, mỗi ô đạt lần đầu +1 điểm đổi quà.

-- 1. Giữ bản sao dữ liệu cũ rồi mới bỏ
create table public.bak_tick_sp_20261204 as select * from public.progress where item_key like 'clf\_c1\_ck\_0\_%';
create table public.bak_checklist_items_20261204 as select * from public.checklist_items where level='c1' and part='Sản phẩm';
alter table public.bak_tick_sp_20261204 enable row level security;
alter table public.bak_checklist_items_20261204 enable row level security;
delete from public.progress where item_key like 'clf\_c1\_ck\_0\_%';
delete from public.checklist_items where level='c1' and part='Sản phẩm';
delete from public.checklist_catalog where part='Sản phẩm';

-- 2. Danh mục 77 ô (bản sao của sp-data.js)
update public.checklist_catalog set sort = sort + 38;
insert into public.checklist_catalog(item_key,part,cat,name,sort,required) values
('clf_c1_ck_sp_tq_goi','Sản phẩm','Tổng quan và gói','Gói Start Up và Pro',0,true),
('clf_c1_ck_sp_tq_app','Sản phẩm','Tổng quan và gói','Tài khoản và các app',1,true),
('clf_c1_ck_sp_tq_chuoi','Sản phẩm','Tổng quan và gói','Chuỗi nhiều chi nhánh',2,true),
('clf_c1_ck_sp_tq_nhatky','Sản phẩm','Tổng quan và gói','Thông tin cửa hàng và nhật ký',3,true),
('clf_c1_ck_sp_0_0','Sản phẩm','Mặt hàng','Mặt hàng',4,true),
('clf_c1_ck_sp_0_1','Sản phẩm','Mặt hàng','Thực đơn',5,true),
('clf_c1_ck_sp_0_2','Sản phẩm','Mặt hàng','Danh mục',6,true),
('clf_c1_ck_sp_0_3','Sản phẩm','Mặt hàng','Nhóm lựa chọn',7,true),
('clf_c1_ck_sp_0_4','Sản phẩm','Mặt hàng','Combo',8,true),
('clf_c1_ck_sp_mh_donvi','Sản phẩm','Mặt hàng','Đơn vị tính',9,true),
('clf_c1_ck_sp_mh_gio','Sản phẩm','Mặt hàng','Tính tiền theo giờ và trọng lượng',10,true),
('clf_c1_ck_sp_mh_giob','Sản phẩm','Mặt hàng','Thời gian bán của mặt hàng',11,true),
('clf_c1_ck_sp_mh_nhap','Sản phẩm','Mặt hàng','Nhập Excel và tạo món từ ảnh',12,true),
('clf_c1_ck_sp_1_0','Sản phẩm','Kho hàng','Nhập - xuất kho',13,true),
('clf_c1_ck_sp_1_1','Sản phẩm','Kho hàng','Danh sách - lịch sử - kiểm kê',14,true),
('clf_c1_ck_sp_kho_nl','Sản phẩm','Kho hàng','Nguyên liệu và định lượng',15,true),
('clf_c1_ck_sp_kho_gv','Sản phẩm','Kho hàng','Giá vốn',16,true),
('clf_c1_ck_sp_kho_ncc','Sản phẩm','Kho hàng','Nhà cung cấp và công nợ',17,true),
('clf_c1_ck_sp_2_0','Sản phẩm','Thiết lập khác','QR Order',18,true),
('clf_c1_ck_sp_2_1','Sản phẩm','Thiết lập khác','Quản lý ca',19,true),
('clf_c1_ck_sp_2_2','Sản phẩm','Thiết lập khác','Thiết lập bàn',20,true),
('clf_c1_ck_sp_2_3','Sản phẩm','Thiết lập khác','Thiết lập bếp',21,true),
('clf_c1_ck_sp_2_4','Sản phẩm','Thiết lập khác','Thiết lập in',22,true),
('clf_c1_ck_sp_2_5','Sản phẩm','Thiết lập khác','Phương thức thanh toán',23,true),
('clf_c1_ck_sp_2_6','Sản phẩm','Thiết lập khác','Thiết lập giao hàng',24,true),
('clf_c1_ck_sp_tl_phi','Sản phẩm','Thiết lập khác','Phí dịch vụ và món mặc định',25,true),
('clf_c1_ck_sp_tl_pin','Sản phẩm','Thiết lập khác','Mã PIN và lý do giảm giá',26,true),
('clf_c1_ck_sp_bh_ban','Sản phẩm','Bán hàng tại quầy','Đơn tại bàn',27,true),
('clf_c1_ck_sp_bh_mangdi','Sản phẩm','Bán hàng tại quầy','Đơn mang đi',28,true),
('clf_c1_ck_sp_bh_giao','Sản phẩm','Bán hàng tại quầy','Đơn giao hàng',29,true),
('clf_c1_ck_sp_bh_suahuy','Sản phẩm','Bán hàng tại quầy','Sửa món và hủy món',30,true),
('clf_c1_ck_sp_bh_chuyen','Sản phẩm','Bán hàng tại quầy','Chuyển bàn, tách đơn, gộp đơn',31,true),
('clf_c1_ck_sp_bh_km','Sản phẩm','Bán hàng tại quầy','Áp khuyến mãi, điểm, chiết khấu',32,true),
('clf_c1_ck_sp_bh_pttt','Sản phẩm','Bán hàng tại quầy','Thanh toán nhiều phương thức',33,true),
('clf_c1_ck_sp_bh_hoan','Sản phẩm','Bán hàng tại quầy','Hoàn tiền và hủy hóa đơn',34,true),
('clf_c1_ck_sp_bh_offline','Sản phẩm','Bán hàng tại quầy','Bán hàng khi mất mạng',35,true),
('clf_c1_ck_sp_bb_app','Sản phẩm','Bar và bếp','App Bar bếp',36,true),
('clf_c1_ck_sp_bb_trangthai','Sản phẩm','Bar và bếp','Trạng thái phục vụ',37,true),
('clf_c1_ck_sp_bb_phieu','Sản phẩm','Bar và bếp','Phiếu kiểm đồ và in lại phiếu',38,true),
('clf_c1_ck_sp_3_0','Sản phẩm','Khách hàng','Danh sách khách hàng',39,true),
('clf_c1_ck_sp_3_1','Sản phẩm','Khách hàng','Nhóm khách hàng',40,true),
('clf_c1_ck_sp_3_2','Sản phẩm','Khách hàng','Thẻ thành viên',41,true),
('clf_c1_ck_sp_kh_diem','Sản phẩm','Khách hàng','Tích điểm và trả bằng điểm',42,true),
('clf_c1_ck_sp_kh_no','Sản phẩm','Khách hàng','Công nợ khách hàng',43,true),
('clf_c1_ck_sp_4_0','Sản phẩm','Khuyến mãi','Khuyến mãi theo phần trăm',44,true),
('clf_c1_ck_sp_4_1','Sản phẩm','Khuyến mãi','Khuyến mãi theo số tiền',45,true),
('clf_c1_ck_sp_4_2','Sản phẩm','Khuyến mãi','Khuyến mãi theo giá món',46,true),
('clf_c1_ck_sp_4_3','Sản phẩm','Khuyến mãi','Khuyến mãi tặng món',47,true),
('clf_c1_ck_sp_km_dk','Sản phẩm','Khuyến mãi','Điều kiện theo kênh và cách áp dụng',48,true),
('clf_c1_ck_sp_5_0','Sản phẩm','Hóa đơn','Hóa đơn bán hàng',49,true),
('clf_c1_ck_sp_5_1','Sản phẩm','Hóa đơn','Hóa đơn điện tử',50,true),
('clf_c1_ck_sp_hd_auto','Sản phẩm','Hóa đơn','Xuất hóa đơn tự động và QR khách tự nhập',51,true),
('clf_c1_ck_sp_6_0','Sản phẩm','Bán online','Grabfood',52,true),
('clf_c1_ck_sp_6_1','Sản phẩm','Bán online','Weborder',53,true),
('clf_c1_ck_sp_ol_shopee','Sản phẩm','Bán online','ShopeeFood',54,true),
('clf_c1_ck_sp_ol_green','Sản phẩm','Bán online','Green Food (Xanh SM Ngon)',55,true),
('clf_c1_ck_sp_ol_zalo','Sản phẩm','Bán online','Zalo OA và Fanpage',56,true),
('clf_c1_ck_sp_7_0','Sản phẩm','Thu chi','Thu - Chi',57,true),
('clf_c1_ck_sp_8_0','Sản phẩm','Nhân viên','Danh sách nhân viên',58,true),
('clf_c1_ck_sp_8_1','Sản phẩm','Nhân viên','Vai trò nhân viên',59,true),
('clf_c1_ck_sp_8_2','Sản phẩm','Nhân viên','Quản lý thiết bị',60,true),
('clf_c1_ck_sp_9_0','Sản phẩm','Chấm công và đặt bàn','Thiết lập chấm công',61,true),
('clf_c1_ck_sp_9_1','Sản phẩm','Chấm công và đặt bàn','Chấm công',62,true),
('clf_c1_ck_sp_9_2','Sản phẩm','Chấm công và đặt bàn','Quản lý chấm công',63,true),
('clf_c1_ck_sp_9_3','Sản phẩm','Chấm công và đặt bàn','Đặt bàn',64,true),
('clf_c1_ck_sp_dl_online','Sản phẩm','Chấm công và đặt bàn','Đặt lịch online',65,true),
('clf_c1_ck_sp_10_0','Sản phẩm','Báo cáo','Báo cáo doanh thu',66,true),
('clf_c1_ck_sp_10_1','Sản phẩm','Báo cáo','Báo cáo mặt hàng',67,true),
('clf_c1_ck_sp_10_2','Sản phẩm','Báo cáo','Báo cáo kho hàng',68,true),
('clf_c1_ck_sp_10_3','Sản phẩm','Báo cáo','Báo cáo tài chính',69,true),
('clf_c1_ck_sp_10_4','Sản phẩm','Báo cáo','Báo cáo khuyến mãi',70,true),
('clf_c1_ck_sp_10_5','Sản phẩm','Báo cáo','Báo cáo nhân viên',71,true),
('clf_c1_ck_sp_bc_quy','Sản phẩm','Báo cáo','Sổ quỹ và giờ chốt báo cáo',72,true),
('clf_c1_ck_sp_th_gia','Sản phẩm','Thuế và kế toán','Thuế và giá đã gồm thuế',73,true),
('clf_c1_ck_sp_th_so','Sản phẩm','Thuế và kế toán','Sổ sách Sapo Tax',74,true),
('clf_c1_ck_sp_th_khai','Sản phẩm','Thuế và kế toán','Lập và nộp tờ khai',75,true),
('clf_c1_ck_sp_th_acc','Sản phẩm','Thuế và kế toán','Sapo Accounting',76,true);
insert into public.checklist_items(id,level,part,category,content,required,sort)
select 'SP_'||substr(item_key,14),'c1',part,cat,name,true,sort*0.5 from public.checklist_catalog where part='Sản phẩm';

-- 3. Phần Sản phẩm chỉ hệ thống ghi. Trình duyệt gửi lên thì bỏ qua (máy còn bản web cũ cũng không tick lại được)
create or replace function public.progress_guard_sp() returns trigger language plpgsql set search_path to 'public' as $$
begin
  if current_user in ('authenticated','anon') then
    if new.item_key like 'clf\_c1\_ck\_0\_%' or new.item_key like 'clf\_c1\_ck\_sp\_%' then return null; end if;
    if tg_op='UPDATE' and old.item_key like 'clf\_c1\_ck\_sp\_%' then return null; end if;
  end if;
  return new;
end $$;
create trigger progress_guard_sp before insert or update on public.progress for each row execute function public.progress_guard_sp();

-- 4. Đạt quiz lần đầu: sáng ô ở Cấp 1 và cộng 1 điểm đổi quà
alter table public.point_ledger add column ref_key text;
create unique index point_ledger_quiz_once on public.point_ledger(lower(email), ref_key) where kind='quiz';
create or replace function public.sp_quiz_passed() returns trigger language plpgsql security definer set search_path to 'public' as $$
declare v_name text; v_uid uuid;
begin
  if not new.passed or new.total < 6 then return null; end if;
  select name into v_name from checklist_catalog where item_key='clf_c1_ck_sp_'||new.item_key;
  if v_name is null then return null; end if;
  select id into v_uid from auth.users where lower(email)=new.email limit 1;
  if v_uid is not null then
    insert into progress(user_id,email,item_key,done,updated_at) values(v_uid,new.email,'clf_c1_ck_sp_'||new.item_key,true,now())
    on conflict (user_id,item_key) do nothing;
  end if;
  insert into point_ledger(email,delta,kind,note,ref_key) values(new.email,1,'quiz',v_name,new.item_key)
  on conflict (lower(email), ref_key) where kind='quiz' do nothing;
  return null;
end $$;
revoke execute on function public.sp_quiz_passed() from public, anon, authenticated;
create trigger sp_quiz_passed after insert on public.sp_quiz_log for each row execute function public.sp_quiz_passed();

-- 5. Ai đã đạt trước hôm nay cũng được tính
with f as (select distinct l.email, l.item_key, c.name from public.sp_quiz_log l join public.checklist_catalog c on c.item_key='clf_c1_ck_sp_'||l.item_key where l.passed and l.total>=6),
p as (insert into public.progress(user_id,email,item_key,done) select u.id,f.email,'clf_c1_ck_sp_'||f.item_key,true from f join auth.users u on lower(u.email)=f.email on conflict (user_id,item_key) do nothing)
insert into public.point_ledger(email,delta,kind,note,ref_key) select email,1,'quiz',name,item_key from f;

-- 6. Tin nhắc sáng thứ 2: đổi chữ "tick" vì phần Sản phẩm giờ làm quiz
do $do$ begin
  execute replace(pg_get_functiondef('public.send_skill_reminders(text)'::regprocedure), 'Bấm để tick nha!', 'Bấm để làm nha!');
end $do$;
