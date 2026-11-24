-- Saved periods: a Square report that covers several days (e.g. Mon–Thu, the
-- span one prep covers), kept as one total. Used on the Usage page to compare
-- prep needs period by period. Not mixed into the daily sales the forecast uses.
create table if not exists public.periods (
  id text primary key, data jsonb not null,
  updated_at timestamptz not null default now(), updated_by uuid default auth.uid());

drop trigger if exists log_periods on public.periods;
create trigger log_periods after insert or update or delete on public.periods
  for each row execute function public.log_change();
drop trigger if exists touch_periods on public.periods;
create trigger touch_periods before insert or update on public.periods
  for each row execute function public.touch_row();

alter table public.periods enable row level security;
drop policy if exists "periods: read" on public.periods;
create policy "periods: read" on public.periods for select to authenticated
  using ((select public.can_access('sales','view') or public.can_access('usage','view') or public.can_access('plan','view')));
drop policy if exists "periods: add" on public.periods;
create policy "periods: add" on public.periods for insert to authenticated
  with check ((select public.can_access('sales','edit')));
drop policy if exists "periods: change" on public.periods;
create policy "periods: change" on public.periods for update to authenticated
  using ((select public.can_access('sales','edit'))) with check ((select public.can_access('sales','edit')));
drop policy if exists "periods: remove" on public.periods;
create policy "periods: remove" on public.periods for delete to authenticated
  using ((select public.can_access('sales','delete')));

revoke all on public.periods from anon;
grant select, insert, update, delete on public.periods to authenticated;

select count(*) as rules from pg_policies where tablename = 'periods';
