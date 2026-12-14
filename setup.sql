-- กีฬาสี NB Hobby : รันใน Supabase > SQL Editor (โปรเจกต์ NB-Toys)

-- 1) ตารางรายชื่อ
create table if not exists public.sports_day_members (
  id uuid primary key default gen_random_uuid(),
  team text not null check (team in ('green','yellow','blue','red')),
  name text not null check (char_length(name) between 1 and 60),
  photo_url text,
  created_at timestamptz not null default now()
);

alter table public.sports_day_members enable row level security;

-- ทุกคนดูรายชื่อได้ / ลงทะเบียนได้ (แก้-ลบ ทำได้เฉพาะแอดมินใน Supabase)
create policy "sportsday read"   on public.sports_day_members for select to anon using (true);
create policy "sportsday insert" on public.sports_day_members for insert to anon with check (true);

-- 2) ที่เก็บรูป (public)
insert into storage.buckets (id, name, public)
values ('sportsday', 'sportsday', true)
on conflict (id) do nothing;

create policy "sportsday upload" on storage.objects
  for insert to anon with check (bucket_id = 'sportsday');

-- ดูรายชื่อทั้งหมดแยกสี:
-- select team, name, photo_url, created_at from sports_day_members order by team, created_at;
