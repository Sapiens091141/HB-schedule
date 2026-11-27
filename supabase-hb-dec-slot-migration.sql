-- ============================================================
-- HB-schedule : ย้ายตาราง HB ตั้งแต่ ธ.ค. 2569 ไปใช้คาบเวลาใหม่
-- รันใน Supabase → SQL Editor → New query → Run  (รันซ้ำได้ปลอดภัย)
--
-- ตั้งแต่ ธ.ค. 2569 เว็บเปิดคาบ HB ใหม่ (ดู plans ใน COURSES ของ index.html)
--   M10  10:00–12:00 → N10 10:15–12:15   (ส–อา)
--   M13  13:00–15:00 → N13 13:15–15:15   (ส–อา)
--   MH17 17:30–19:30 → N17 17:45–19:45   (จ–ศ)
-- ตารางที่กรอกล่วงหน้าไว้แล้วด้วยรหัสเดิม จะไม่มีช่องให้ติ๊กในเดือนใหม่
-- สคริปต์นี้เปลี่ยนรหัสเฉพาะแถวที่ iso_date >= 2026-12-01 ข้อมูลเดือนก่อนไม่ถูกแตะ
-- ============================================================

begin;

update public.schedules
   set slots = array_replace(array_replace(array_replace(slots,'M10','N10'),'M13','N13'),'MH17','N17')
 where iso_date >= '2026-12-01'
   and slots && array['M10','M13','MH17'];

update public.leave_requests
   set slot = case slot when 'M10' then 'N10' when 'M13' then 'N13' else 'N17' end
 where iso_date >= '2026-12-01' and slot in ('M10','M13','MH17');

update public.lesson_logs
   set slot = case slot when 'M10' then 'N10' when 'M13' then 'N13' else 'N17' end
 where iso_date >= '2026-12-01' and slot in ('M10','M13','MH17');

commit;

-- ตรวจหลังรัน (ต้องได้ 0 ทุกแถว):
--   select count(*) from public.schedules      where iso_date >= '2026-12-01' and slots && array['M10','M13','MH17'];
--   select count(*) from public.leave_requests where iso_date >= '2026-12-01' and slot in ('M10','M13','MH17');
--   select count(*) from public.lesson_logs    where iso_date >= '2026-12-01' and slot in ('M10','M13','MH17');
