-- ============================================================
-- HB-schedule : รวมคาบ N10/N13/N17 กลับเข้า M10/M13/MH17
-- รันใน Supabase → SQL Editor → New query → Run  (รันซ้ำได้ปลอดภัย)
--
-- ตั้งแต่ ธ.ค. 2569 เวลาที่เลื่อน 15 นาทีอยู่ในคาบเดิม (plans.times ใน index.html)
--   M10  → 10:15–12:15 · M13 → 13:15–15:15 · MH17 → 17:45–19:45   (เดือนก่อนยังแสดงเวลาเดิม)
-- รหัส N10/N13/N17 เลิกใช้แล้ว เว็บไม่รู้จัก — ข้อมูลที่ยังเป็นรหัสนี้จะไม่แสดง
-- สคริปต์นี้ย้ายทุกแถวกลับรหัสเดิม คนที่อยู่ทั้ง 2 รหัสจะรวมเป็นแถวเดียว
-- ============================================================

begin;

-- ตารางเรียน: แทนรหัสในอาร์เรย์ แล้วตัดตัวซ้ำ (คนที่ติ๊กไว้ทั้ง M10 และ N10 วันเดียวกัน)
update public.schedules s
   set slots = (select array_agg(distinct x order by x)
                  from unnest(array_replace(array_replace(array_replace(s.slots,'N10','M10'),'N13','M13'),'N17','MH17')) x)
 where s.slots && array['N10','N13','N17'];

-- การลา / บันทึกการเรียน: ย้ายรหัส เฉพาะแถวที่ยังไม่มีแถวรหัสเดิมของคน+วันเดียวกัน
update public.leave_requests n
   set slot = case n.slot when 'N10' then 'M10' when 'N13' then 'M13' else 'MH17' end
 where n.slot in ('N10','N13','N17')
   and not exists (select 1 from public.leave_requests m
                    where m.student_id = n.student_id and m.iso_date = n.iso_date
                      and m.slot = case n.slot when 'N10' then 'M10' when 'N13' then 'M13' else 'MH17' end);

update public.lesson_logs n
   set slot = case n.slot when 'N10' then 'M10' when 'N13' then 'M13' else 'MH17' end
 where n.slot in ('N10','N13','N17')
   and not exists (select 1 from public.lesson_logs m
                    where m.student_id = n.student_id and m.iso_date = n.iso_date
                      and m.slot = case n.slot when 'N10' then 'M10' when 'N13' then 'M13' else 'MH17' end);

commit;

-- ตรวจหลังรัน — ต้องได้ 0 ทุกแถว
-- ถ้าการลา/บันทึกยังเหลือ = คนเดียวกันมีทั้ง 2 รหัสในวันเดียวกัน สคริปต์ไม่ลบให้ (กันข้อมูลหาย) ให้ดูแล้วลบแถวที่ไม่ต้องการเอง
select 'schedules' t, count(*) from public.schedules      where slots && array['N10','N13','N17']
union all
select 'leave_requests', count(*) from public.leave_requests where slot in ('N10','N13','N17')
union all
select 'lesson_logs',    count(*) from public.lesson_logs    where slot in ('N10','N13','N17');
