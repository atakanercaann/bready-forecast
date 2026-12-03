-- Waste list: one row per entry (unsold dish, expired prep, loss while making),
-- so two people can add waste at the same time without overwriting each other.
-- Run once in Supabase: SQL Editor > New query > paste > Run. Safe to run again.
-- Who may do what: anyone who can enter sales can add waste (closing team included);
-- only people who can delete sales (Manager, Admin) can delete an entry.
create table if not exists public.waste (
  id text primary key, data jsonb not null,
  updated_at timestamptz not null default now(), updated_by uuid default auth.uid());

drop trigger if exists log_waste on public.waste;
create trigger log_waste after insert or update or delete on public.waste
  for each row execute function public.log_change();
drop trigger if exists touch_waste on public.waste;
create trigger touch_waste before insert or update on public.waste
  for each row execute function public.touch_row();

alter table public.waste enable row level security;
drop policy if exists "waste: read" on public.waste;
create policy "waste: read" on public.waste for select to authenticated
  using ((select public.can_access('usage','view') or public.can_access('plan','view') or public.can_access('sales','view')));
drop policy if exists "waste: add" on public.waste;
create policy "waste: add" on public.waste for insert to authenticated
  with check ((select public.can_access('sales','edit')));
drop policy if exists "waste: change" on public.waste;
create policy "waste: change" on public.waste for update to authenticated
  using ((select public.can_access('sales','edit'))) with check ((select public.can_access('sales','edit')));
drop policy if exists "waste: remove" on public.waste;
create policy "waste: remove" on public.waste for delete to authenticated
  using ((select public.can_access('sales','delete')));

revoke all on public.waste from anon;
grant select, insert, update, delete on public.waste to authenticated;

select count(*) as rules from pg_policies where tablename = 'waste';
