-- Run this once in Supabase Dashboard -> SQL Editor.
-- This stores one shared, server-side total for your profile website.

create table if not exists public.profile_stats (
  id boolean primary key default true check (id = true),
  views bigint not null default 0
);

insert into public.profile_stats (id, views)
values (true, 0)
on conflict (id) do nothing;

-- Increment atomically and return the new total.
create or replace function public.record_profile_view()
returns bigint
language plpgsql
security definer
set search_path = public
as $$
declare
  new_total bigint;
begin
  update public.profile_stats
  set views = views + 1
  where id = true
  returning views into new_total;

  return new_total;
end;
$$;

-- Read the existing total without incrementing it.
create or replace function public.get_profile_views()
returns bigint
language sql
security definer
set search_path = public
as $$
  select views from public.profile_stats where id = true;
$$;

-- Visitors can call only the two functions, not read or edit the table directly.
revoke all on table public.profile_stats from anon, authenticated;
revoke all on function public.record_profile_view() from public;
revoke all on function public.get_profile_views() from public;
grant execute on function public.record_profile_view() to anon, authenticated;
grant execute on function public.get_profile_views() to anon, authenticated;
