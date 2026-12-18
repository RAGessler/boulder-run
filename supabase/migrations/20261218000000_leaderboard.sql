-- Boulder Run leaderboard. Paste this into the Supabase SQL editor and run it once.
create table if not exists public.scores (
  id          bigint generated always as identity primary key,
  name        text    not null check (char_length(btrim(name)) between 1 and 16),
  score       integer not null check (score >= 0),
  distance    integer not null check (distance >= 0),
  bananas     integer not null check (bananas >= 0),
  close_calls integer not null check (close_calls >= 0),
  duration_s  integer not null check (duration_s between 1 and 7200),
  created_at  timestamptz not null default now(),
  -- the score must add up, and the run can't be faster than the game allows
  check (score = distance + bananas * 100 + close_calls * 25),
  check (distance <= duration_s * 55 + 50),
  check (bananas <= distance / 5 + 5),
  check (close_calls <= distance / 3 + 5)
);

create index if not exists scores_top on public.scores (score desc, created_at);

alter table public.scores enable row level security;

-- anyone can read the board and add a run; nobody can edit or delete through the API
drop policy if exists "read scores" on public.scores;
create policy "read scores" on public.scores for select to anon, authenticated using (true);
drop policy if exists "add score" on public.scores;
create policy "add score" on public.scores for insert to anon, authenticated with check (true);

grant select, insert on public.scores to anon, authenticated;
