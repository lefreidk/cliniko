-- Cliniko initial schema for Supabase PostgreSQL
create extension if not exists pgcrypto;

create type public.app_role as enum ('patient', 'doctor', 'admin');
create type public.appointment_status as enum ('pending', 'confirmed', 'cancelled', 'completed');

create table public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null default '',
  phone text,
  role public.app_role not null default 'patient',
  preferred_language text not null default 'ar' check (preferred_language in ('ar','fr')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.specialties (
  id uuid primary key default gen_random_uuid(),
  name_ar text not null,
  name_fr text not null,
  slug text not null unique,
  created_at timestamptz not null default now()
);

create table public.doctors (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null unique references public.profiles(id) on delete cascade,
  specialty_id uuid references public.specialties(id) on delete set null,
  clinic_name text,
  bio_ar text,
  bio_fr text,
  wilaya text not null default '',
  commune text not null default '',
  address text,
  consultation_fee numeric(10,2) check (consultation_fee is null or consultation_fee >= 0),
  verified boolean not null default false,
  active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.doctor_availability (
  id uuid primary key default gen_random_uuid(),
  doctor_id uuid not null references public.doctors(id) on delete cascade,
  weekday smallint not null check (weekday between 0 and 6),
  start_time time not null,
  end_time time not null,
  slot_minutes integer not null default 30 check (slot_minutes between 10 and 240),
  active boolean not null default true,
  check (end_time > start_time),
  unique (doctor_id, weekday, start_time, end_time)
);

create table public.appointments (
  id uuid primary key default gen_random_uuid(),
  patient_id uuid not null references public.profiles(id) on delete restrict,
  doctor_id uuid not null references public.doctors(id) on delete restrict,
  starts_at timestamptz not null,
  ends_at timestamptz not null,
  status public.appointment_status not null default 'pending',
  patient_note text,
  cancellation_reason text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (ends_at > starts_at),
  -- A slot cannot be booked twice, including pending/confirmed appointments.
  unique (doctor_id, starts_at)
);

create index appointments_patient_start_idx on public.appointments(patient_id, starts_at desc);
create index appointments_doctor_start_idx on public.appointments(doctor_id, starts_at desc);
create index doctors_search_idx on public.doctors(wilaya, commune, verified, active);

create or replace function public.handle_new_user()
returns trigger language plpgsql security definer set search_path = '' as $$
begin
  insert into public.profiles (id, full_name, phone, role, preferred_language)
  values (
    new.id,
    coalesce(new.raw_user_meta_data ->> 'full_name', ''),
    new.raw_user_meta_data ->> 'phone',
    'patient',
    case when new.raw_user_meta_data ->> 'preferred_language' = 'fr' then 'fr' else 'ar' end
  );
  return new;
end;
$$;

create trigger on_auth_user_created
after insert on auth.users
for each row execute procedure public.handle_new_user();

create or replace function public.set_updated_at()
returns trigger language plpgsql as $$
begin new.updated_at = now(); return new; end;
$$;
create trigger profiles_updated_at before update on public.profiles for each row execute function public.set_updated_at();
create trigger doctors_updated_at before update on public.doctors for each row execute function public.set_updated_at();
create trigger appointments_updated_at before update on public.appointments for each row execute function public.set_updated_at();

alter table public.profiles enable row level security;
alter table public.specialties enable row level security;
alter table public.doctors enable row level security;
alter table public.doctor_availability enable row level security;
alter table public.appointments enable row level security;

create or replace function public.current_app_role()
returns public.app_role language sql stable security definer set search_path = '' as $$
  select role from public.profiles where id = (select auth.uid())
$$;

create policy "profiles readable by owner or admin" on public.profiles
for select to authenticated using (id = (select auth.uid()) or public.current_app_role() = 'admin');
create policy "users update own basic profile" on public.profiles
for update to authenticated using (id = (select auth.uid()))
with check (id = (select auth.uid()) and role = (select role from public.profiles p where p.id = (select auth.uid())));

create policy "specialties visible to everyone" on public.specialties
for select to anon, authenticated using (true);
create policy "verified active doctors visible" on public.doctors
for select to anon, authenticated using ((verified and active) or user_id = (select auth.uid()) or public.current_app_role() = 'admin');
create policy "doctor can update own doctor profile" on public.doctors
for update to authenticated using (user_id = (select auth.uid()) or public.current_app_role() = 'admin')
with check (user_id = (select auth.uid()) or public.current_app_role() = 'admin');
create policy "availability visible for public doctors or owner" on public.doctor_availability
for select to anon, authenticated using (
  exists (select 1 from public.doctors d where d.id = doctor_id and ((d.verified and d.active) or d.user_id = (select auth.uid()) or public.current_app_role() = 'admin'))
);
create policy "doctor manages own availability" on public.doctor_availability
for all to authenticated using (
  exists (select 1 from public.doctors d where d.id = doctor_id and (d.user_id = (select auth.uid()) or public.current_app_role() = 'admin'))
) with check (
  exists (select 1 from public.doctors d where d.id = doctor_id and (d.user_id = (select auth.uid()) or public.current_app_role() = 'admin'))
);
create policy "patient or doctor sees own appointments" on public.appointments
for select to authenticated using (
  patient_id = (select auth.uid()) or exists (select 1 from public.doctors d where d.id = doctor_id and d.user_id = (select auth.uid())) or public.current_app_role() = 'admin'
);
create policy "patient books for self" on public.appointments
for insert to authenticated with check (
  patient_id = (select auth.uid()) and public.current_app_role() = 'patient' and
  exists (select 1 from public.doctors d where d.id = doctor_id and d.verified and d.active)
);
create policy "patient or doctor updates appointment safely" on public.appointments
for update to authenticated using (
  patient_id = (select auth.uid()) or exists (select 1 from public.doctors d where d.id = doctor_id and d.user_id = (select auth.uid())) or public.current_app_role() = 'admin'
) with check (
  patient_id = (select auth.uid()) or exists (select 1 from public.doctors d where d.id = doctor_id and d.user_id = (select auth.uid())) or public.current_app_role() = 'admin'
);

insert into public.specialties (name_ar, name_fr, slug) values
('طب عام', 'Médecine générale', 'general-practice'),
('طب القلب', 'Cardiologie', 'cardiology'),
('طب الأطفال', 'Pédiatrie', 'pediatrics'),
('الأمراض الجلدية', 'Dermatologie', 'dermatology'),
('طب العيون', 'Ophtalmologie', 'ophthalmology'),
('طب الأسنان', 'Médecine dentaire', 'dentistry'),
('أمراض النساء والتوليد', 'Gynécologie-obstétrique', 'gynecology'),
('الأمراض العصبية', 'Neurologie', 'neurology'),
('الطب النفسي', 'Psychiatrie', 'psychiatry'),
('جراحة العظام', 'Orthopédie', 'orthopedics')
on conflict (slug) do nothing;

-- IMPORTANT: roles are intentionally not client-editable. Doctor/admin role assignment
-- and doctor verification must be performed by a trusted admin process, never from app input.
