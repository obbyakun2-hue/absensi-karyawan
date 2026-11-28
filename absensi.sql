-- ============================================================
-- ABSENSI KARYAWAN — jalankan file ini 1x di Supabase SQL Editor
-- (Supabase > SQL Editor > New query > tempel semua > Run)
-- ============================================================

create table if not exists public.absensi_users (
  id uuid primary key default gen_random_uuid(),
  nama text unique not null,
  pin text not null,
  role text not null default 'karyawan',
  gaji_pokok int not null default 0,
  aktif bool not null default true,
  created_at timestamptz not null default now()
);

create table if not exists public.absensi_records (
  id uuid primary key default gen_random_uuid(),
  user_nama text not null,
  tanggal date not null,
  checkin_at timestamptz,
  checkout_at timestamptz,
  foto_in text,
  foto_out text,
  lat_in float8, lng_in float8, jarak_in int,
  lat_out float8, lng_out float8,
  status text,
  created_at timestamptz not null default now(),
  unique (user_nama, tanggal)
);

create table if not exists public.absensi_izin (
  id uuid primary key default gen_random_uuid(),
  user_nama text not null,
  jenis text not null,
  tanggal_mulai date not null,
  tanggal_selesai date not null,
  alasan text,
  status text not null default 'menunggu',
  created_at timestamptz not null default now()
);

create table if not exists public.absensi_settings (
  id int primary key,
  kantor_lat float8,
  kantor_lng float8,
  radius_m int not null default 100,
  potongan_telat int not null default 0
);

alter table public.absensi_users enable row level security;
alter table public.absensi_records enable row level security;
alter table public.absensi_izin enable row level security;
alter table public.absensi_settings enable row level security;

drop policy if exists "absensi terbuka" on public.absensi_users;
drop policy if exists "absensi terbuka" on public.absensi_records;
drop policy if exists "absensi terbuka" on public.absensi_izin;
drop policy if exists "absensi terbuka" on public.absensi_settings;

create policy "absensi terbuka" on public.absensi_users for all using (true) with check (true);
create policy "absensi terbuka" on public.absensi_records for all using (true) with check (true);
create policy "absensi terbuka" on public.absensi_izin for all using (true) with check (true);
create policy "absensi terbuka" on public.absensi_settings for all using (true) with check (true);

insert into public.absensi_settings (id, radius_m, potongan_telat)
values (1, 100, 5000)
on conflict (id) do nothing;

insert into public.absensi_users (nama, pin, role, gaji_pokok) values
  ('Admin',  '9999', 'admin',    0),
  ('Genduk', '1111', 'karyawan', 0),
  ('Gedol',  '2222', 'karyawan', 0),
  ('Mursid', '3333', 'karyawan', 0)
on conflict (nama) do nothing;
