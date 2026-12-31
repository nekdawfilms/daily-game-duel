-- Run after creating both users under Authentication > Users.
-- Put your two emails in here IN THE DASHBOARD only. Don't commit them to GitHub.
insert into public.players (user_id, slot, name)
select id, 'p1', 'Player 1' from auth.users where email = 'first-email@example.com';
insert into public.players (user_id, slot, name)
select id, 'p2', 'Player 2' from auth.users where email = 'second-email@example.com';
select slot, name from public.players; -- should show two rows
