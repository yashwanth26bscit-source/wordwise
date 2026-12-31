-- WordWise Cloud Database Schema (Supabase / PostgreSQL)
-- Run this script in your Supabase project's SQL Editor to create the tables
-- and Row Level Security (RLS) policies used by WordWise's CloudSyncService.

-- 1. User profiles
create table if not exists public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  email text not null unique,
  display_name text not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- 2. Learning progress (learned words, favourites, streaks, XP, goals)
create table if not exists public.user_progress (
  user_id uuid primary key references public.profiles (id) on delete cascade,
  learned_word_ids text[] not null default '{}',
  bookmarked_word_ids text[] not null default '{}',
  mastered_pair_ids text[] not null default '{}',
  bookmarked_pair_ids text[] not null default '{}',
  recently_studied_word_ids text[] not null default '{}',
  xp integer not null default 0,
  streak_days integer not null default 0,
  daily_goal integer not null default 5,
  today_studied_count integer not null default 0,
  last_study_date date,
  updated_at timestamptz not null default now()
);

-- 3. Quiz results history
create table if not exists public.quiz_results (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles (id) on delete cascade,
  mode text not null,
  correct integer not null,
  total integer not null,
  xp_earned integer not null,
  completed_at timestamptz not null default now()
);

-- 4. Daily learning reminders
create table if not exists public.learning_reminders (
  user_id uuid primary key references public.profiles (id) on delete cascade,
  enabled boolean not null default false,
  hour integer not null default 20 check (hour between 0 and 23),
  minute integer not null default 0 check (minute between 0 and 59),
  days integer[] not null default '{1,2,3,4,5,6,7}',
  updated_at timestamptz not null default now()
);

-- Enable Row Level Security (RLS)
alter table public.profiles enable row level security;
alter table public.user_progress enable row level security;
alter table public.quiz_results enable row level security;
alter table public.learning_reminders enable row level security;

-- Policies: each authenticated user can only read/write their own rows
create policy "Users can view own profile"
  on public.profiles for select using (auth.uid() = id);
create policy "Users can upsert own profile"
  on public.profiles for all using (auth.uid() = id) with check (auth.uid() = id);

create policy "Users can manage own progress"
  on public.user_progress for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

create policy "Users can manage own quiz results"
  on public.quiz_results for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

create policy "Users can manage own reminders"
  on public.learning_reminders for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
