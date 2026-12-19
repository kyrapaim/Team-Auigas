-- Augustos lesson-plan server: Supabase tables.
-- Paste into the Supabase dashboard: SQL Editor -> New query -> Run.
-- Safe to run again.
--
-- Only non-personal data lives here. Students' progress stays on their phones.
-- Row Level Security is on and there are no policies, so the public (anon)
-- key can read nothing. Only the server, using the secret key, can.

-- Curriculum skills the AI may cite. Kyra edits these in the Table Editor.
create table if not exists public.curriculum_items (
  code        text primary key,               -- e.g. EF07MA02
  source      text not null,                  -- e.g. BNCC
  subject     text not null,                  -- e.g. matematica
  grade       int  not null check (grade between 1 and 12),
  text        text not null,                  -- official wording, in Portuguese
  keywords    text[] not null default '{}',   -- words that match a topic
  url         text not null,
  year        int  not null,
  verified    boolean not null default false, -- true only after checking the official source and license
  updated_at  timestamptz not null default now()
);

-- Plans already generated, so the same request is not paid for twice.
create table if not exists public.plan_cache (
  cache_key   text primary key,               -- topic, grade, minutes, audience, language
  plan        jsonb not null,
  model       text not null,
  created_at  timestamptz not null default now()
);

alter table public.curriculum_items enable row level security;
alter table public.plan_cache       enable row level security;

-- Keep updated_at current when Kyra edits a row.
create or replace function public.touch_updated_at() returns trigger
language plpgsql set search_path = '' as $$
begin
  new.updated_at = now();
  return new;
end $$;

drop trigger if exists curriculum_items_touch on public.curriculum_items;
create trigger curriculum_items_touch before update on public.curriculum_items
  for each row execute function public.touch_updated_at();
