-- Keifa Indonesia: initial Supabase schema
-- Run in Supabase SQL Editor. Configure Auth providers separately.
create extension if not exists pgcrypto;

create type public.app_role as enum ('superadmin','admin','teacher','student');
create table public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  username text unique,
  full_name text not null default '',
  role public.app_role not null default 'student',
  created_at timestamptz not null default now()
);
create table public.classes (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  level text not null default 'N5',
  created_at timestamptz not null default now()
);
create table public.enrollments (
  id uuid primary key default gen_random_uuid(),
  student_id uuid not null references public.profiles(id) on delete cascade,
  class_id uuid not null references public.classes(id) on delete cascade,
  created_at timestamptz not null default now(),
  unique(student_id,class_id)
);
create table public.lessons (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  description text default '',
  level text not null default 'N5',
  category text not null default 'Bunpou',
  content jsonb not null default '{}'::jsonb,
  published boolean not null default false,
  created_by uuid references public.profiles(id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create table public.question_bank (
  id uuid primary key default gen_random_uuid(),
  prompt text not null,
  options jsonb not null,
  correct_index integer not null check (correct_index between 0 and 7),
  explanation text default '',
  level text not null default 'N5',
  category text not null default 'Bunpou',
  approved boolean not null default false,
  created_by uuid references public.profiles(id),
  created_at timestamptz not null default now()
);
create table public.exams (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  level text not null default 'N5',
  duration_minutes integer not null default 30,
  question_count integer not null default 20,
  published boolean not null default false,
  starts_at timestamptz,
  ends_at timestamptz,
  created_at timestamptz not null default now()
);
create table public.exam_attempts (
  id uuid primary key default gen_random_uuid(),
  exam_id uuid references public.exams(id),
  student_id uuid not null references public.profiles(id),
  question_snapshot jsonb not null,
  answers jsonb not null default '{}'::jsonb,
  score numeric,
  started_at timestamptz not null default now(),
  submitted_at timestamptz
);
create table public.attendance (
  id uuid primary key default gen_random_uuid(),
  student_id uuid not null references public.profiles(id),
  class_id uuid references public.classes(id),
  check_in timestamptz not null default now(),
  latitude double precision,
  longitude double precision,
  status text not null default 'present',
  note text
);
create table public.flashcards (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid references public.profiles(id),
  front text not null,
  back text not null,
  level text not null default 'N5',
  created_at timestamptz not null default now()
);
create table public.flashcard_reviews (
  id uuid primary key default gen_random_uuid(),
  flashcard_id uuid not null references public.flashcards(id) on delete cascade,
  student_id uuid not null references public.profiles(id) on delete cascade,
  rating text not null check (rating in ('again','known')),
  reviewed_at timestamptz not null default now()
);
create table public.audit_logs (
  id uuid primary key default gen_random_uuid(),
  actor_id uuid references public.profiles(id),
  action text not null,
  entity text not null,
  entity_id text,
  metadata jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

create or replace function public.current_app_role()
returns public.app_role language sql stable security definer set search_path=public
as $$ select role from public.profiles where id=auth.uid() $$;

alter table public.profiles enable row level security;
alter table public.classes enable row level security;
alter table public.enrollments enable row level security;
alter table public.lessons enable row level security;
alter table public.question_bank enable row level security;
alter table public.exams enable row level security;
alter table public.exam_attempts enable row level security;
alter table public.attendance enable row level security;
alter table public.flashcards enable row level security;
alter table public.flashcard_reviews enable row level security;
alter table public.audit_logs enable row level security;

create policy "profiles read self or staff" on public.profiles for select to authenticated
using (id=auth.uid() or public.current_app_role() in ('superadmin','admin','teacher'));
create policy "profiles update self" on public.profiles for update to authenticated
using (id=auth.uid()) with check (id=auth.uid());
create policy "staff manage classes" on public.classes for all to authenticated
using (public.current_app_role() in ('superadmin','admin','teacher'))
with check (public.current_app_role() in ('superadmin','admin','teacher'));
create policy "enrollments visible to student or staff" on public.enrollments for select to authenticated
using (student_id=auth.uid() or public.current_app_role() in ('superadmin','admin','teacher'));
create policy "staff manage enrollments" on public.enrollments for all to authenticated
using (public.current_app_role() in ('superadmin','admin','teacher'))
with check (public.current_app_role() in ('superadmin','admin','teacher'));
create policy "published lessons readable" on public.lessons for select to authenticated
using (published or public.current_app_role() in ('superadmin','admin','teacher'));
create policy "staff manage lessons" on public.lessons for all to authenticated
using (public.current_app_role() in ('superadmin','admin','teacher'))
with check (public.current_app_role() in ('superadmin','admin','teacher'));
create policy "approved questions readable by signed in" on public.question_bank for select to authenticated
using (approved or public.current_app_role() in ('superadmin','admin','teacher'));
create policy "staff manage question bank" on public.question_bank for all to authenticated
using (public.current_app_role() in ('superadmin','admin','teacher'))
with check (public.current_app_role() in ('superadmin','admin','teacher'));
create policy "published exams readable" on public.exams for select to authenticated
using (published or public.current_app_role() in ('superadmin','admin','teacher'));
create policy "staff manage exams" on public.exams for all to authenticated
using (public.current_app_role() in ('superadmin','admin','teacher'))
with check (public.current_app_role() in ('superadmin','admin','teacher'));
create policy "student sees own attempts" on public.exam_attempts for select to authenticated
using (student_id=auth.uid() or public.current_app_role() in ('superadmin','admin','teacher'));
create policy "student inserts own attempt" on public.exam_attempts for insert to authenticated
with check (student_id=auth.uid());
create policy "student updates own attempt" on public.exam_attempts for update to authenticated
using (student_id=auth.uid() and submitted_at is null) with check (student_id=auth.uid());
create policy "student sees own attendance" on public.attendance for select to authenticated
using (student_id=auth.uid() or public.current_app_role() in ('superadmin','admin','teacher'));
create policy "student inserts own attendance" on public.attendance for insert to authenticated
with check (student_id=auth.uid());
create policy "flashcards visible to owner or shared" on public.flashcards for select to authenticated
using (owner_id is null or owner_id=auth.uid() or public.current_app_role() in ('superadmin','admin','teacher'));
create policy "staff manage flashcards" on public.flashcards for all to authenticated
using (public.current_app_role() in ('superadmin','admin','teacher'))
with check (public.current_app_role() in ('superadmin','admin','teacher'));
create policy "student manages own reviews" on public.flashcard_reviews for all to authenticated
using (student_id=auth.uid()) with check (student_id=auth.uid());
create policy "staff reads audit logs" on public.audit_logs for select to authenticated
using (public.current_app_role() in ('superadmin','admin'));
create policy "authenticated inserts audit logs" on public.audit_logs for insert to authenticated
with check (actor_id=auth.uid());

-- IMPORTANT SECURITY TODO before production:
-- 1. Create profiles on signup with a trusted trigger or server-side function.
-- 2. Restrict role changes: never allow users to update their own role.
-- 3. Do not expose correct_index to student clients during an active exam.
--    Serve exam questions and grade answers through a server-side Edge Function.
-- 4. Add location radius validation on server; GPS browser values are untrusted.
-- 5. Add class-scoped teacher policies and storage bucket policies.
-- 6. Admin role assignment must be performed only by a trusted service/admin.
