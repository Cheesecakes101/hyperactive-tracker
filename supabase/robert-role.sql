-- Robert role: can see everything, but can only tick tasks done/undone and add notes
-- (used by the Robert page). Run after setup.sql.
alter table public.members drop constraint if exists members_role_check;
alter table public.members add constraint members_role_check check (role in ('owner','editor','viewer','robert'));

drop policy if exists "robert updates tasks" on public.items;
create policy "robert updates tasks" on public.items for update to authenticated
  using (public.my_role() = 'robert' and collection = 'tasks')
  with check (public.my_role() = 'robert' and collection = 'tasks');

create or replace function public.robert_limits() returns trigger
language plpgsql security definer set search_path = public as $$
declare k text;
begin
  if public.my_role() = 'robert' then
    for k in select jsonb_object_keys(old.data || new.data) loop
      if k not in ('status','doneAt','prevStatus','updatedAt','notes')
         and (old.data -> k) is distinct from (new.data -> k) then
        raise exception 'Robert can only mark tasks done or add notes';
      end if;
    end loop;
    if (new.data ->> 'notes') is not null
       and coalesce(old.data ->> 'notes','') <> ''
       and position(old.data ->> 'notes' in new.data ->> 'notes') <> 1 then
      raise exception 'Robert can add notes but not change earlier ones';
    end if;
  end if;
  return new;
end $$;
drop trigger if exists robert_limits on public.items;
create trigger robert_limits before update on public.items for each row execute function public.robert_limits();

update public.members set role = 'robert' where email = 'rob@hyperactive360.com';
select * from public.members;
