-- Run once in the Supabase SQL Editor.
create table public.players (
  user_id uuid primary key references auth.users on delete cascade,
  slot text not null unique check (slot in ('p1','p2')),
  name text not null check (char_length(name) between 1 and 20)
);
create table public.scores (
  date date not null,
  game text not null check (game in ('krillion','noillirk','dartwords','headcount')),
  player text not null check (player in ('p1','p2')),
  score numeric not null check (score >= 0),
  missed boolean not null default false,
  shot text,
  primary key (date, game, player),
  check (game <> 'krillion' or score <= 700),
  check (game <> 'dartwords' or missed or (score in (1,2,3,4,5,6,7,8,9,10))),
  check (game = 'dartwords' or not missed)
);
create table public.season (
  id int primary key default 1 check (id = 1),
  start date not null
);
insert into public.season (start) values ('2027-01-01');

-- Which player is the signed-in person (null for everyone else).
create function public.my_slot() returns text
language sql stable security definer set search_path = '' as
$$ select slot from public.players where user_id = auth.uid() $$;

alter table public.players enable row level security;
alter table public.scores enable row level security;
alter table public.season enable row level security;

grant select on public.players, public.scores, public.season to anon, authenticated;
grant update (name) on public.players to authenticated;
grant insert, update, delete on public.scores to authenticated;
grant update (start) on public.season to authenticated;

create policy "anyone reads" on public.players for select using (true);
create policy "anyone reads" on public.scores for select using (true);
create policy "anyone reads" on public.season for select using (true);
create policy "rename yourself" on public.players for update to authenticated
  using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy "add your own" on public.scores for insert to authenticated
  with check (player = public.my_slot());
create policy "change your own" on public.scores for update to authenticated
  using (player = public.my_slot()) with check (player = public.my_slot());
create policy "remove your own" on public.scores for delete to authenticated
  using (player = public.my_slot());
create policy "players set the start" on public.season for update to authenticated
  using (public.my_slot() is not null) with check (public.my_slot() is not null);

-- Private screenshot storage: only the two players can look, each writes their own folder.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('shots', 'shots', false, 2097152, array['image/jpeg']);
create policy "players view shots" on storage.objects for select to authenticated
  using (bucket_id = 'shots' and public.my_slot() is not null);
create policy "add own shots" on storage.objects for insert to authenticated
  with check (bucket_id = 'shots' and (storage.foldername(name))[1] = public.my_slot());
create policy "delete own shots" on storage.objects for delete to authenticated
  using (bucket_id = 'shots' and (storage.foldername(name))[1] = public.my_slot());
