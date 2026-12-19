-- Add-only schema: existing learner_profiles & learner_progress are preserved.
create table public.learner_collections (
 id uuid primary key default gen_random_uuid(),
 owner_id uuid not null default auth.uid(),
 profile_id uuid not null,
 title text not null check (char_length(btrim(title)) between 1 and 100),
 words jsonb not null check (jsonb_typeof(words)='array' and jsonb_array_length(words) between 1 and 500 and octet_length(words::text)<400000),
 notes text not null default '' check (char_length(notes)<=1500),
 exclusions text not null default '' check (char_length(exclusions)<=1500),
 created_at timestamptz not null default now(),
 updated_at timestamptz not null default now(),
 unique(id,profile_id,owner_id),
 foreign key(profile_id,owner_id) references public.learner_profiles(id,owner_id) on delete cascade
);
create index learner_collections_owner_profile_idx on public.learner_collections(owner_id,profile_id);
create table public.learner_collection_progress (
 collection_id uuid not null,
 owner_id uuid not null default auth.uid(),
 profile_id uuid not null,
 state jsonb not null default '{}' check (jsonb_typeof(state)='object' and octet_length(state::text)<2000000),
 updated_at timestamptz not null default now(),
 primary key(profile_id,collection_id),
 foreign key(collection_id,profile_id,owner_id) references public.learner_collections(id,profile_id,owner_id) on delete cascade
);
create index learner_collection_progress_owner_idx on public.learner_collection_progress(owner_id,profile_id);
create index learner_collection_progress_fk_idx on public.learner_collection_progress(collection_id,profile_id,owner_id);
alter table public.learner_collections enable row level security;
alter table public.learner_collection_progress enable row level security;
revoke all on public.learner_collections,public.learner_collection_progress from anon, authenticated;
grant select,insert,update,delete on public.learner_collections,public.learner_collection_progress to authenticated;
create policy collections_own on public.learner_collections for all to authenticated using ((select auth.uid())=owner_id) with check ((select auth.uid())=owner_id);
create policy collection_progress_own on public.learner_collection_progress for all to authenticated using ((select auth.uid())=owner_id) with check ((select auth.uid())=owner_id);
-- Global quota: maximum 20 paid requests per calendar month and 5/day (UTC), even under concurrency.
create table public.academy_ai_quota (month date primary key,total integer not null check (total between 0 and 20),day date not null,daily integer not null check(daily between 0 and 5));
alter table public.academy_ai_quota enable row level security;
revoke all on public.academy_ai_quota from public,anon,authenticated;
grant select,insert,update on public.academy_ai_quota to service_role;
create or replace function public.academy_ai_claim(p_owner uuid) returns boolean language plpgsql security invoker set search_path='' as $$
declare d date := (now() at time zone 'UTC')::date; m date := date_trunc('month',d)::date; claimed integer;
begin
 if p_owner is null then return false; end if;
 insert into public.academy_ai_quota as q(month,total,day,daily) values(m,1,d,1)
 on conflict(month) do update set total=q.total+1,day=d,daily=case when q.day=d then q.daily+1 else 1 end
 where q.total<20 and (q.day<>d or q.daily<5) returning total into claimed;
 return claimed is not null;
end; $$;
revoke all on function public.academy_ai_claim(uuid) from public,anon,authenticated;
grant execute on function public.academy_ai_claim(uuid) to service_role;
