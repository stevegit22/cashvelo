-- Run this once in Supabase Dashboard > SQL Editor.
create table if not exists public.records (
  id text not null,
  user_id uuid not null references auth.users(id) on delete cascade,
  kind text not null check (kind in ('money','wifi')),
  data jsonb not null,
  updated_at timestamptz not null default now(),
  primary key (user_id, id)
);
alter table public.records enable row level security;
create policy "Users can read their own records"
on public.records for select to authenticated
using (auth.uid() = user_id);
create policy "Users can insert their own records"
on public.records for insert to authenticated
with check (auth.uid() = user_id);
create policy "Users can update their own records"
on public.records for update to authenticated
using (auth.uid() = user_id)
with check (auth.uid() = user_id);
create policy "Users can delete their own records"
on public.records for delete to authenticated
using (auth.uid() = user_id);
