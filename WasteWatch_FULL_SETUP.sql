-- WasteWatch FULL SETUP (v2 + v3 + v4 + v5 in the right order). Run ONCE in a NEW Supabase project: SQL Editor > New query > paste all > Run.
-- Safe to re-run. Works in any project (no project ID inside).


-- ======================== v2 main database ========================
-- WasteWatch backend v2 (project jwykewyhstlpvdekylmf)
-- Run ONCE in Supabase Dashboard > SQL Editor. Safe to re-run. Never put a service_role/secret key in the HTML.
create extension if not exists pgcrypto;

-- Works on a brand-new project too: create the complaints table if it does not exist yet
create table if not exists public.complaints(id uuid primary key default gen_random_uuid(), created_at timestamptz not null default now());

-- 1. Reference data: the 29 corporations and their zones (generated from the website's own list)
create table if not exists public.corporations(name text primary key);
create table if not exists public.zones(
  corporation text not null references public.corporations(name) on delete cascade,
  zone text not null, primary key(corporation, zone));
alter table public.corporations enable row level security;
alter table public.zones enable row level security;
drop policy if exists "Read corporations" on public.corporations;
drop policy if exists "Read zones" on public.zones;
create policy "Read corporations" on public.corporations for select to anon, authenticated using (true);
create policy "Read zones" on public.zones for select to anon, authenticated using (true);
grant select on public.corporations, public.zones to anon, authenticated;

insert into public.corporations(name) values
('Brihanmumbai Municipal Corporation'),
('Pune Municipal Corporation'),
('Nagpur Municipal Corporation'),
('Thane Municipal Corporation'),
('Nashik Municipal Corporation'),
('Pimpri-Chinchwad Municipal Corporation'),
('Chhatrapati Sambhajinagar Municipal Corporation'),
('Vasai-Virar City Municipal Corporation'),
('Kalyan-Dombivli Municipal Corporation'),
('Navi Mumbai Municipal Corporation'),
('Akola Municipal Corporation'),
('Amravati Municipal Corporation'),
('Latur City Municipal Corporation'),
('Chandrapur Municipal Corporation'),
('Ahilyanagar Municipal Corporation'),
('Solapur Municipal Corporation'),
('Kolhapur Municipal Corporation'),
('Sangli-Miraj-Kupwad Municipal Corporation'),
('Malegaon Municipal Corporation'),
('Bhiwandi-Nizampur Municipal Corporation'),
('Mira-Bhayander Municipal Corporation'),
('Dhule Municipal Corporation'),
('Jalgaon Municipal Corporation'),
('Parbhani Municipal Corporation'),
('Nanded-Waghala Municipal Corporation'),
('Ulhasnagar Municipal Corporation'),
('Panvel Municipal Corporation'),
('Ichalkaranji Municipal Corporation'),
('Jalna City Municipal Corporation')
on conflict do nothing;
insert into public.zones(corporation,zone) values
('Brihanmumbai Municipal Corporation','Zone 1 – City'),
('Brihanmumbai Municipal Corporation','Zone 2 – Eastern Suburbs'),
('Brihanmumbai Municipal Corporation','Zone 3 – Western Suburbs'),
('Brihanmumbai Municipal Corporation','Zone 4 – Harbour'),
('Brihanmumbai Municipal Corporation','Zone 5 – Extended Suburbs'),
('Pune Municipal Corporation','Zone 1 – Shivajinagar'),
('Pune Municipal Corporation','Zone 2 – Kothrud'),
('Pune Municipal Corporation','Zone 3 – Hadapsar'),
('Pune Municipal Corporation','Zone 4 – Aundh'),
('Pune Municipal Corporation','Zone 5 – Yerwada'),
('Nagpur Municipal Corporation','Zone 1 – Dharampeth'),
('Nagpur Municipal Corporation','Zone 2 – Hanuman Nagar'),
('Nagpur Municipal Corporation','Zone 3 – Sitabuldi'),
('Nagpur Municipal Corporation','Zone 4 – Sonegaon'),
('Nagpur Municipal Corporation','Zone 5 – Ambazari'),
('Thane Municipal Corporation','Zone 1 – Naupada'),
('Thane Municipal Corporation','Zone 2 – Wagle Estate'),
('Thane Municipal Corporation','Zone 3 – Kalwa'),
('Thane Municipal Corporation','Zone 4 – Majiwada'),
('Thane Municipal Corporation','Zone 5 – Mumbra'),
('Nashik Municipal Corporation','Zone 1 – Panchavati'),
('Nashik Municipal Corporation','Zone 2 – Nashik Road'),
('Nashik Municipal Corporation','Zone 3 – Satpur'),
('Nashik Municipal Corporation','Zone 4 – Cidco'),
('Nashik Municipal Corporation','Zone 5 – Nashik East'),
('Pimpri-Chinchwad Municipal Corporation','Zone 1 – Pimpri'),
('Pimpri-Chinchwad Municipal Corporation','Zone 2 – Chinchwad'),
('Pimpri-Chinchwad Municipal Corporation','Zone 3 – Nigdi'),
('Pimpri-Chinchwad Municipal Corporation','Zone 4 – Akurdi'),
('Pimpri-Chinchwad Municipal Corporation','Zone 5 – Bhosari'),
('Chhatrapati Sambhajinagar Municipal Corporation','Zone 1 – Cidco'),
('Chhatrapati Sambhajinagar Municipal Corporation','Zone 2 – Osmanpura'),
('Chhatrapati Sambhajinagar Municipal Corporation','Zone 3 – Kranti Chowk'),
('Chhatrapati Sambhajinagar Municipal Corporation','Zone 4 – Garkheda'),
('Chhatrapati Sambhajinagar Municipal Corporation','Zone 5 – Waluj'),
('Vasai-Virar City Municipal Corporation','Zone 1 – Vasai'),
('Vasai-Virar City Municipal Corporation','Zone 2 – Virar'),
('Vasai-Virar City Municipal Corporation','Zone 3 – Nalasopara'),
('Vasai-Virar City Municipal Corporation','Zone 4 – Naigaon'),
('Vasai-Virar City Municipal Corporation','Zone 5 – Sativali'),
('Kalyan-Dombivli Municipal Corporation','Zone 1 – Kalyan East'),
('Kalyan-Dombivli Municipal Corporation','Zone 2 – Kalyan West'),
('Kalyan-Dombivli Municipal Corporation','Zone 3 – Dombivli East'),
('Kalyan-Dombivli Municipal Corporation','Zone 4 – Dombivli West'),
('Kalyan-Dombivli Municipal Corporation','Zone 5 – Titwala'),
('Navi Mumbai Municipal Corporation','Zone 1 – Vashi'),
('Navi Mumbai Municipal Corporation','Zone 2 – Nerul'),
('Navi Mumbai Municipal Corporation','Zone 3 – Belapur'),
('Navi Mumbai Municipal Corporation','Zone 4 – Airoli'),
('Navi Mumbai Municipal Corporation','Zone 5 – Kharghar'),
('Akola Municipal Corporation','Zone 1 – Ward A'),
('Akola Municipal Corporation','Zone 2 – Ward B'),
('Akola Municipal Corporation','Zone 3 – Ward C'),
('Akola Municipal Corporation','Zone 4 – Ward D'),
('Akola Municipal Corporation','Zone 5 – Ward E'),
('Amravati Municipal Corporation','Zone 1 – Camp Area'),
('Amravati Municipal Corporation','Zone 2 – Rajapeth'),
('Amravati Municipal Corporation','Zone 3 – Badnera'),
('Amravati Municipal Corporation','Zone 4 – Frezerpura'),
('Amravati Municipal Corporation','Zone 5 – Gadge Nagar'),
('Latur City Municipal Corporation','Zone 1 – Ward A'),
('Latur City Municipal Corporation','Zone 2 – Ward B'),
('Latur City Municipal Corporation','Zone 3 – Ward C'),
('Latur City Municipal Corporation','Zone 4 – Ward D'),
('Latur City Municipal Corporation','Zone 5 – Ward E'),
('Chandrapur Municipal Corporation','Zone 1 – Ward A'),
('Chandrapur Municipal Corporation','Zone 2 – Ward B'),
('Chandrapur Municipal Corporation','Zone 3 – Ward C'),
('Chandrapur Municipal Corporation','Zone 4 – Ward D'),
('Chandrapur Municipal Corporation','Zone 5 – Ward E'),
('Ahilyanagar Municipal Corporation','Zone 1 – Ward A'),
('Ahilyanagar Municipal Corporation','Zone 2 – Ward B'),
('Ahilyanagar Municipal Corporation','Zone 3 – Ward C'),
('Ahilyanagar Municipal Corporation','Zone 4 – Ward D'),
('Ahilyanagar Municipal Corporation','Zone 5 – Ward E'),
('Solapur Municipal Corporation','Zone 1 – Ward A'),
('Solapur Municipal Corporation','Zone 2 – Ward B'),
('Solapur Municipal Corporation','Zone 3 – Ward C'),
('Solapur Municipal Corporation','Zone 4 – Ward D'),
('Solapur Municipal Corporation','Zone 5 – Ward E'),
('Kolhapur Municipal Corporation','Zone 1 – Ward A'),
('Kolhapur Municipal Corporation','Zone 2 – Ward B'),
('Kolhapur Municipal Corporation','Zone 3 – Ward C'),
('Kolhapur Municipal Corporation','Zone 4 – Ward D'),
('Kolhapur Municipal Corporation','Zone 5 – Ward E'),
('Sangli-Miraj-Kupwad Municipal Corporation','Zone 1 – Sangli'),
('Sangli-Miraj-Kupwad Municipal Corporation','Zone 2 – Miraj'),
('Sangli-Miraj-Kupwad Municipal Corporation','Zone 3 – Kupwad'),
('Sangli-Miraj-Kupwad Municipal Corporation','Zone 4 – Ward D'),
('Sangli-Miraj-Kupwad Municipal Corporation','Zone 5 – Ward E'),
('Malegaon Municipal Corporation','Zone 1 – Ward A'),
('Malegaon Municipal Corporation','Zone 2 – Ward B'),
('Malegaon Municipal Corporation','Zone 3 – Ward C'),
('Malegaon Municipal Corporation','Zone 4 – Ward D'),
('Malegaon Municipal Corporation','Zone 5 – Ward E'),
('Bhiwandi-Nizampur Municipal Corporation','Zone 1 – Ward A'),
('Bhiwandi-Nizampur Municipal Corporation','Zone 2 – Ward B'),
('Bhiwandi-Nizampur Municipal Corporation','Zone 3 – Ward C'),
('Bhiwandi-Nizampur Municipal Corporation','Zone 4 – Ward D'),
('Bhiwandi-Nizampur Municipal Corporation','Zone 5 – Ward E'),
('Mira-Bhayander Municipal Corporation','Zone 1 – Mira Road'),
('Mira-Bhayander Municipal Corporation','Zone 2 – Bhayander East'),
('Mira-Bhayander Municipal Corporation','Zone 3 – Bhayander West'),
('Mira-Bhayander Municipal Corporation','Zone 4 – Ward D'),
('Mira-Bhayander Municipal Corporation','Zone 5 – Ward E'),
('Dhule Municipal Corporation','Zone 1 – Ward A'),
('Dhule Municipal Corporation','Zone 2 – Ward B'),
('Dhule Municipal Corporation','Zone 3 – Ward C'),
('Dhule Municipal Corporation','Zone 4 – Ward D'),
('Dhule Municipal Corporation','Zone 5 – Ward E'),
('Jalgaon Municipal Corporation','Zone 1 – Ward A'),
('Jalgaon Municipal Corporation','Zone 2 – Ward B'),
('Jalgaon Municipal Corporation','Zone 3 – Ward C'),
('Jalgaon Municipal Corporation','Zone 4 – Ward D'),
('Jalgaon Municipal Corporation','Zone 5 – Ward E'),
('Parbhani Municipal Corporation','Zone 1 – Ward A'),
('Parbhani Municipal Corporation','Zone 2 – Ward B'),
('Parbhani Municipal Corporation','Zone 3 – Ward C'),
('Parbhani Municipal Corporation','Zone 4 – Ward D'),
('Parbhani Municipal Corporation','Zone 5 – Ward E'),
('Nanded-Waghala Municipal Corporation','Zone 1 – Nanded'),
('Nanded-Waghala Municipal Corporation','Zone 2 – Waghala'),
('Nanded-Waghala Municipal Corporation','Zone 3 – Ward C'),
('Nanded-Waghala Municipal Corporation','Zone 4 – Ward D'),
('Nanded-Waghala Municipal Corporation','Zone 5 – Ward E'),
('Ulhasnagar Municipal Corporation','Zone 1 – Ward A'),
('Ulhasnagar Municipal Corporation','Zone 2 – Ward B'),
('Ulhasnagar Municipal Corporation','Zone 3 – Ward C'),
('Ulhasnagar Municipal Corporation','Zone 4 – Ward D'),
('Ulhasnagar Municipal Corporation','Zone 5 – Ward E'),
('Panvel Municipal Corporation','Zone 1 – Ward A'),
('Panvel Municipal Corporation','Zone 2 – Ward B'),
('Panvel Municipal Corporation','Zone 3 – Ward C'),
('Panvel Municipal Corporation','Zone 4 – Ward D'),
('Panvel Municipal Corporation','Zone 5 – Ward E'),
('Ichalkaranji Municipal Corporation','Zone 1 – Ward A'),
('Ichalkaranji Municipal Corporation','Zone 2 – Ward B'),
('Ichalkaranji Municipal Corporation','Zone 3 – Ward C'),
('Ichalkaranji Municipal Corporation','Zone 4 – Ward D'),
('Ichalkaranji Municipal Corporation','Zone 5 – Ward E'),
('Jalna City Municipal Corporation','Zone 1 – Ward A'),
('Jalna City Municipal Corporation','Zone 2 – Ward B'),
('Jalna City Municipal Corporation','Zone 3 – Ward C'),
('Jalna City Municipal Corporation','Zone 4 – Ward D'),
('Jalna City Municipal Corporation','Zone 5 – Ward E')
on conflict do nothing;

-- 2. Complaints table
alter table public.complaints add column if not exists tracking_code text;
alter table public.complaints add column if not exists title text;
alter table public.complaints add column if not exists description text;
alter table public.complaints add column if not exists category text;
alter table public.complaints add column if not exists location text;
alter table public.complaints add column if not exists city text;
alter table public.complaints add column if not exists corporation text;
alter table public.complaints add column if not exists zone text;
alter table public.complaints add column if not exists reporter_name text;
alter table public.complaints add column if not exists photo_url text;
alter table public.complaints add column if not exists status text not null default 'Pending';
alter table public.complaints add column if not exists created_at timestamptz not null default now();
create unique index if not exists complaints_tracking_code_uidx on public.complaints(tracking_code);
create index if not exists complaints_corp_zone_idx on public.complaints(corporation, zone);

-- Validation (NOT VALID = applies to new rows only, so old test data cannot block this script)
alter table public.complaints drop constraint if exists complaints_valid;
alter table public.complaints add constraint complaints_valid check (
  tracking_code ~ '^WW-[A-Za-z0-9]{1,8}-Z[0-9X]-[0-9]{4,6}$'
  and status in ('Pending','In Progress','Resolved')
  and category in ('Garbage overflow','Missed collection','Illegal dumping','Broken / damaged bin','Waste segregation violation','Public litter','Construction debris','E-waste','Medical waste','Other')
  and length(description) between 3 and 2000 and length(location) between 2 and 300
  and (reporter_name is null or length(reporter_name) <= 100)
  and (photo_url is null or photo_url like 'https://%.supabase.co/storage/v1/object/public/waste-photos/%')
) not valid;
alter table public.complaints drop constraint if exists complaints_zone_fk;
alter table public.complaints add constraint complaints_zone_fk foreign key (corporation, zone)
  references public.zones(corporation, zone) not valid;

-- 3. Officers (created in Authentication > Users, then approved with approve_officer below)
create table if not exists public.officer_profiles(
  user_id uuid primary key references auth.users(id) on delete cascade,
  email text not null, officer_name text,
  corporation text not null references public.corporations(name),
  zone text, created_at timestamptz not null default now());
alter table public.officer_profiles drop constraint if exists officer_zone_fk;
alter table public.officer_profiles add constraint officer_zone_fk foreign key (corporation, zone)
  references public.zones(corporation, zone) not valid;   -- zone NULL = whole corporation
alter table public.officer_profiles enable row level security;
drop policy if exists "Officers can read their own profile" on public.officer_profiles;
create policy "Officers can read their own profile" on public.officer_profiles for select to authenticated using (auth.uid() = user_id);
grant select on public.officer_profiles to authenticated;

create or replace function public.is_officer_for(p_corp text, p_zone text) returns boolean
language sql stable security definer set search_path = public as $$
  select exists(select 1 from public.officer_profiles p where p.user_id = auth.uid()
    and p.corporation = p_corp and (p.zone is null or p.zone = p_zone));
$$;
revoke all on function public.is_officer_for(text,text) from public, anon;
grant execute on function public.is_officer_for(text,text) to authenticated;

create or replace function public.approve_officer(p_email text, p_name text, p_corp text, p_zone text default null)
returns void language plpgsql security definer set search_path = public, auth as $$
declare v_uid uuid;
begin
  select id into v_uid from auth.users where lower(email) = lower(p_email);
  if v_uid is null then raise exception 'Create % in Authentication > Users first', p_email; end if;
  insert into public.officer_profiles(user_id,email,officer_name,corporation,zone)
  values (v_uid, lower(p_email), p_name, p_corp, nullif(p_zone,''))
  on conflict (user_id) do update set email=excluded.email, officer_name=excluded.officer_name,
    corporation=excluded.corporation, zone=excluded.zone;
end $$;
revoke all on function public.approve_officer(text,text,text,text) from public, anon, authenticated;

-- 4. Complaint permissions: public can file + read; ONLY officers change status, via complaint_updates
alter table public.complaints enable row level security;
drop policy if exists "Anyone can submit complaints" on public.complaints;
drop policy if exists "Anyone can view complaints" on public.complaints;
drop policy if exists "Public can read complaints" on public.complaints;
drop policy if exists "Approved officers update assigned complaints" on public.complaints;
create policy "Anyone can submit complaints" on public.complaints for insert to anon, authenticated with check (status = 'Pending');
create policy "Anyone can view complaints" on public.complaints for select to anon, authenticated using (true);
revoke all on public.complaints from anon, authenticated;
grant select on public.complaints to anon, authenticated;
grant insert (tracking_code,title,description,category,location,city,corporation,zone,reporter_name,photo_url,status)
  on public.complaints to anon, authenticated;   -- created_at/id are server-controlled

drop view if exists public.public_complaints;
create view public.public_complaints with (security_invoker = true) as
select id, tracking_code, title, description, category, location, city, corporation, zone, reporter_name, photo_url, status, created_at
from public.complaints;
grant select on public.public_complaints to anon, authenticated;

-- 5. Status timeline. An officer inserts an update; a trigger syncs complaints.status atomically.
create table if not exists public.complaint_updates(
  id bigint generated always as identity primary key,
  tracking_code text not null references public.complaints(tracking_code) on delete cascade,
  status text not null check (status in ('Pending','In Progress','Resolved')),
  message text check (message is null or length(message) <= 500),
  created_by uuid not null references auth.users(id),
  created_at timestamptz not null default now());
create index if not exists complaint_updates_code_idx on public.complaint_updates(tracking_code, created_at);
alter table public.complaint_updates enable row level security;
drop policy if exists "Anyone can read complaint updates" on public.complaint_updates;
drop policy if exists "Approved officers add complaint updates" on public.complaint_updates;
create policy "Anyone can read complaint updates" on public.complaint_updates for select to anon, authenticated using (true);
create policy "Approved officers add complaint updates" on public.complaint_updates for insert to authenticated
with check (created_by = auth.uid() and exists (
  select 1 from public.complaints c where c.tracking_code = complaint_updates.tracking_code
  and public.is_officer_for(c.corporation, c.zone)));
grant select on public.complaint_updates to anon, authenticated;
grant insert on public.complaint_updates to authenticated;

create or replace function public.sync_complaint_status() returns trigger
language plpgsql security definer set search_path = public as $$
begin update public.complaints set status = new.status where tracking_code = new.tracking_code; return new; end $$;
drop trigger if exists trg_sync_complaint_status on public.complaint_updates;
create trigger trg_sync_complaint_status after insert on public.complaint_updates
for each row execute function public.sync_complaint_status();

-- 6. Votes: table is private; the site uses two functions (no one can read or delete other people's device IDs)
create table if not exists public.complaint_votes(
  id bigint generated always as identity primary key,
  tracking_code text not null references public.complaints(tracking_code) on delete cascade,
  voter_id text not null, created_at timestamptz not null default now(),
  unique(tracking_code, voter_id));
alter table public.complaint_votes enable row level security;
drop policy if exists "Public can read votes" on public.complaint_votes;
drop policy if exists "Public can add votes" on public.complaint_votes;
drop policy if exists "Public can remove own device vote" on public.complaint_votes;
revoke all on public.complaint_votes from anon, authenticated;

create or replace function public.toggle_vote(p_code text, p_voter text)
returns table(vote_count int, voted boolean) language plpgsql security definer set search_path = public as $$
begin
  if length(p_voter) not between 8 and 120 then raise exception 'invalid voter id'; end if;
  if not exists(select 1 from public.complaints where tracking_code = p_code) then raise exception 'unknown report'; end if;
  delete from public.complaint_votes where tracking_code = p_code and voter_id = p_voter;
  if found then voted := false;
  else insert into public.complaint_votes(tracking_code, voter_id) values (p_code, p_voter); voted := true; end if;
  select count(*)::int into vote_count from public.complaint_votes where tracking_code = p_code;
  return next;
end $$;
create or replace function public.vote_summary(p_voter text)
returns table(tracking_code text, vote_count int, voted boolean) language sql stable security definer set search_path = public as $$
  select v.tracking_code, count(*)::int, coalesce(bool_or(v.voter_id = p_voter), false)
  from public.complaint_votes v group by v.tracking_code;
$$;
revoke all on function public.toggle_vote(text,text), public.vote_summary(text) from public;
grant execute on function public.toggle_vote(text,text), public.vote_summary(text) to anon, authenticated;

-- 7. Photo bucket: public read, upload only with the site's tracking-code filename, jpeg/png/webp, 5 MB
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('waste-photos','waste-photos',true,5242880,array['image/jpeg','image/png','image/webp'])
on conflict (id) do update set public = true, file_size_limit = 5242880, allowed_mime_types = array['image/jpeg','image/png','image/webp'];
drop policy if exists "Public can upload waste photos" on storage.objects;
drop policy if exists "Public can view waste photos" on storage.objects;
create policy "Public can upload waste photos" on storage.objects for insert to anon, authenticated
with check (bucket_id = 'waste-photos' and name ~ '^WW-[A-Za-z0-9]{1,8}-Z[0-9X]-[0-9]{4,6}\.jpg$');
create policy "Public can view waste photos" on storage.objects for select to anon, authenticated using (bucket_id = 'waste-photos');

-- 8. ADD AN OFFICER (after creating the user in Authentication > Users). Zone text must match the site exactly:
-- select public.approve_officer('officer@nmc.gov.in', 'Officer Name', 'Nagpur Municipal Corporation', 'Zone 1 – Dharampeth');
-- Leave zone as null to give access to the whole corporation:
-- select public.approve_officer('head@nmc.gov.in', 'Head Officer', 'Nagpur Municipal Corporation', null);


-- ======================== v3 contacts + spam limit ========================
-- WasteWatch backend v3 extras. Run ONCE in SQL Editor, AFTER WasteWatch_Backend_v2.sql. Safe to re-run.

-- 1. Reporter contact: private. Only officers of the matching corporation/zone can read it.
create table if not exists public.complaint_contacts(
  tracking_code text primary key references public.complaints(tracking_code) on delete cascade,
  contact text not null check (length(contact) between 3 and 120),
  created_at timestamptz not null default now());
alter table public.complaint_contacts enable row level security;
drop policy if exists "New reports can add a contact" on public.complaint_contacts;
drop policy if exists "Officers read contacts in their area" on public.complaint_contacts;
create policy "New reports can add a contact" on public.complaint_contacts for insert to anon, authenticated
with check (exists (select 1 from public.complaints c where c.tracking_code = complaint_contacts.tracking_code
  and c.created_at > now() - interval '10 minutes'));
create policy "Officers read contacts in their area" on public.complaint_contacts for select to authenticated
using (exists (select 1 from public.complaints c where c.tracking_code = complaint_contacts.tracking_code
  and public.is_officer_for(c.corporation, c.zone)));
revoke all on public.complaint_contacts from anon, authenticated;
grant insert (tracking_code, contact) on public.complaint_contacts to anon, authenticated;
grant select on public.complaint_contacts to authenticated;

-- 2. Spam protection: max 15 new reports per network (IP) per hour. Only a hash of the IP is kept, and it is not public.
alter table public.complaints add column if not exists submitter_hash text;
create index if not exists complaints_submitter_idx on public.complaints(submitter_hash, created_at);
revoke select on public.complaints from anon, authenticated;
grant select (id, tracking_code, title, description, category, location, city, corporation, zone, reporter_name, photo_url, status, created_at)
  on public.complaints to anon, authenticated;

create or replace function public.limit_complaint_rate() returns trigger
language plpgsql security definer set search_path = public, extensions as $$
declare h json; ip text; n int;
begin
  begin h := current_setting('request.headers', true)::json; exception when others then h := null; end;
  ip := coalesce(h->>'cf-connecting-ip', split_part(coalesce(h->>'x-forwarded-for',''), ',', 1));
  if ip is null or ip = '' then return new; end if;
  new.submitter_hash := encode(digest(ip || ':wastewatch', 'sha256'), 'hex');
  select count(*) into n from public.complaints where submitter_hash = new.submitter_hash and created_at > now() - interval '1 hour';
  if n >= 15 then raise exception 'Too many reports from your network. Try again later.'; end if;
  return new;
end $$;
drop trigger if exists trg_limit_complaint_rate on public.complaints;
create trigger trg_limit_complaint_rate before insert on public.complaints
for each row execute function public.limit_complaint_rate();
-- To change the limit, edit the number 15 above and run this file again.


-- ======================== v4 all Maharashtra ========================
-- WasteWatch v4: cover ALL of Maharashtra. Run ONCE in SQL Editor, after v2 and v3. Safe to re-run.
-- The 29 municipal corporations stay as they are. Every other area is covered by 34 "District (Other Areas)" regions,
-- each with its talukas as zones (Mumbai City/Suburban are fully inside the Brihanmumbai corporation).
insert into public.corporations(name) values
('Ahilyanagar District (Other Areas)'),
('Akola District (Other Areas)'),
('Amravati District (Other Areas)'),
('Chhatrapati Sambhajinagar District (Other Areas)'),
('Beed District (Other Areas)'),
('Bhandara District (Other Areas)'),
('Buldhana District (Other Areas)'),
('Chandrapur District (Other Areas)'),
('Dhule District (Other Areas)'),
('Gadchiroli District (Other Areas)'),
('Gondia District (Other Areas)'),
('Hingoli District (Other Areas)'),
('Jalgaon District (Other Areas)'),
('Jalna District (Other Areas)'),
('Kolhapur District (Other Areas)'),
('Latur District (Other Areas)'),
('Nagpur District (Other Areas)'),
('Nanded District (Other Areas)'),
('Nandurbar District (Other Areas)'),
('Nashik District (Other Areas)'),
('Dharashiv District (Other Areas)'),
('Parbhani District (Other Areas)'),
('Pune District (Other Areas)'),
('Raigad District (Other Areas)'),
('Ratnagiri District (Other Areas)'),
('Sangli District (Other Areas)'),
('Satara District (Other Areas)'),
('Sindhudurg District (Other Areas)'),
('Solapur District (Other Areas)'),
('Thane District (Other Areas)'),
('Palghar District (Other Areas)'),
('Wardha District (Other Areas)'),
('Washim District (Other Areas)'),
('Yavatmal District (Other Areas)')
on conflict do nothing;
insert into public.zones(corporation,zone) values
('Ahilyanagar District (Other Areas)','Zone 1 – Akola'),
('Ahilyanagar District (Other Areas)','Zone 2 – Jamkhed'),
('Ahilyanagar District (Other Areas)','Zone 3 – Karjat'),
('Ahilyanagar District (Other Areas)','Zone 4 – Kopargaon'),
('Ahilyanagar District (Other Areas)','Zone 5 – Ahilyanagar'),
('Ahilyanagar District (Other Areas)','Zone 6 – Nevasa'),
('Ahilyanagar District (Other Areas)','Zone 7 – Parner'),
('Ahilyanagar District (Other Areas)','Zone 8 – Pathardi'),
('Ahilyanagar District (Other Areas)','Zone 9 – Rahata'),
('Ahilyanagar District (Other Areas)','Zone 10 – Rahuri'),
('Ahilyanagar District (Other Areas)','Zone 11 – Sangamner'),
('Ahilyanagar District (Other Areas)','Zone 12 – Shevgaon'),
('Ahilyanagar District (Other Areas)','Zone 13 – Shrigonda'),
('Ahilyanagar District (Other Areas)','Zone 14 – Shrirampur'),
('Akola District (Other Areas)','Zone 1 – Akola'),
('Akola District (Other Areas)','Zone 2 – Akot'),
('Akola District (Other Areas)','Zone 3 – Balapur'),
('Akola District (Other Areas)','Zone 4 – Barshitakli'),
('Akola District (Other Areas)','Zone 5 – Murtijapur'),
('Akola District (Other Areas)','Zone 6 – Patur'),
('Akola District (Other Areas)','Zone 7 – Telhara'),
('Amravati District (Other Areas)','Zone 1 – Achalpur'),
('Amravati District (Other Areas)','Zone 2 – Amravati'),
('Amravati District (Other Areas)','Zone 3 – Anjangaon Surji'),
('Amravati District (Other Areas)','Zone 4 – Bhatkuli'),
('Amravati District (Other Areas)','Zone 5 – Chandur Railway'),
('Amravati District (Other Areas)','Zone 6 – Chandurbazar'),
('Amravati District (Other Areas)','Zone 7 – Chikhaldara'),
('Amravati District (Other Areas)','Zone 8 – Daryapur'),
('Amravati District (Other Areas)','Zone 9 – Dhamangaon Railway'),
('Amravati District (Other Areas)','Zone 10 – Dharni'),
('Amravati District (Other Areas)','Zone 11 – Morshi'),
('Amravati District (Other Areas)','Zone 12 – Nandgaon Khandeshwar'),
('Amravati District (Other Areas)','Zone 13 – Teosa'),
('Amravati District (Other Areas)','Zone 14 – Warud'),
('Chhatrapati Sambhajinagar District (Other Areas)','Zone 1 – Chhatrapati Sambhajinagar'),
('Chhatrapati Sambhajinagar District (Other Areas)','Zone 2 – Gangapur'),
('Chhatrapati Sambhajinagar District (Other Areas)','Zone 3 – Kannad'),
('Chhatrapati Sambhajinagar District (Other Areas)','Zone 4 – Khuldabad'),
('Chhatrapati Sambhajinagar District (Other Areas)','Zone 5 – Paithan'),
('Chhatrapati Sambhajinagar District (Other Areas)','Zone 6 – Phulambri'),
('Chhatrapati Sambhajinagar District (Other Areas)','Zone 7 – Sillod'),
('Chhatrapati Sambhajinagar District (Other Areas)','Zone 8 – Soegaon'),
('Chhatrapati Sambhajinagar District (Other Areas)','Zone 9 – Vaijapur'),
('Beed District (Other Areas)','Zone 1 – Ambejogai'),
('Beed District (Other Areas)','Zone 2 – Ashti'),
('Beed District (Other Areas)','Zone 3 – Beed'),
('Beed District (Other Areas)','Zone 4 – Dharur'),
('Beed District (Other Areas)','Zone 5 – Georai'),
('Beed District (Other Areas)','Zone 6 – Kaij'),
('Beed District (Other Areas)','Zone 7 – Manjlegaon'),
('Beed District (Other Areas)','Zone 8 – Parli'),
('Beed District (Other Areas)','Zone 9 – Patoda'),
('Beed District (Other Areas)','Zone 10 – Shirur Kasar'),
('Beed District (Other Areas)','Zone 11 – Wadwani'),
('Bhandara District (Other Areas)','Zone 1 – Bhandara'),
('Bhandara District (Other Areas)','Zone 2 – Lakhandur'),
('Bhandara District (Other Areas)','Zone 3 – Lakhani'),
('Bhandara District (Other Areas)','Zone 4 – Mohadi'),
('Bhandara District (Other Areas)','Zone 5 – Pauni'),
('Bhandara District (Other Areas)','Zone 6 – Sakoli'),
('Bhandara District (Other Areas)','Zone 7 – Tumsar'),
('Buldhana District (Other Areas)','Zone 1 – Buldhana'),
('Buldhana District (Other Areas)','Zone 2 – Chikhli'),
('Buldhana District (Other Areas)','Zone 3 – Deulgaon Raja'),
('Buldhana District (Other Areas)','Zone 4 – Jalgaon Jamod'),
('Buldhana District (Other Areas)','Zone 5 – Khamgaon'),
('Buldhana District (Other Areas)','Zone 6 – Lonar'),
('Buldhana District (Other Areas)','Zone 7 – Malkapur'),
('Buldhana District (Other Areas)','Zone 8 – Mehkar'),
('Buldhana District (Other Areas)','Zone 9 – Motala'),
('Buldhana District (Other Areas)','Zone 10 – Nandura'),
('Buldhana District (Other Areas)','Zone 11 – Sangrampur'),
('Buldhana District (Other Areas)','Zone 12 – Shegaon'),
('Buldhana District (Other Areas)','Zone 13 – Sindkhed Raja'),
('Chandrapur District (Other Areas)','Zone 1 – Ballarpur'),
('Chandrapur District (Other Areas)','Zone 2 – Bhadravati'),
('Chandrapur District (Other Areas)','Zone 3 – Brahmapuri'),
('Chandrapur District (Other Areas)','Zone 4 – Chandrapur'),
('Chandrapur District (Other Areas)','Zone 5 – Chimur'),
('Chandrapur District (Other Areas)','Zone 6 – Gondpipri'),
('Chandrapur District (Other Areas)','Zone 7 – Jiwati'),
('Chandrapur District (Other Areas)','Zone 8 – Korpana'),
('Chandrapur District (Other Areas)','Zone 9 – Mul'),
('Chandrapur District (Other Areas)','Zone 10 – Nagbhid'),
('Chandrapur District (Other Areas)','Zone 11 – Pombhurna'),
('Chandrapur District (Other Areas)','Zone 12 – Rajura'),
('Chandrapur District (Other Areas)','Zone 13 – Saoli'),
('Chandrapur District (Other Areas)','Zone 14 – Sindewahi'),
('Chandrapur District (Other Areas)','Zone 15 – Warora'),
('Dhule District (Other Areas)','Zone 1 – Dhule'),
('Dhule District (Other Areas)','Zone 2 – Sakri'),
('Dhule District (Other Areas)','Zone 3 – Shirpur'),
('Dhule District (Other Areas)','Zone 4 – Shindkheda'),
('Gadchiroli District (Other Areas)','Zone 1 – Aheri'),
('Gadchiroli District (Other Areas)','Zone 2 – Armori'),
('Gadchiroli District (Other Areas)','Zone 3 – Bhamragad'),
('Gadchiroli District (Other Areas)','Zone 4 – Chamorshi'),
('Gadchiroli District (Other Areas)','Zone 5 – Desaiganj'),
('Gadchiroli District (Other Areas)','Zone 6 – Dhanora'),
('Gadchiroli District (Other Areas)','Zone 7 – Etapalli'),
('Gadchiroli District (Other Areas)','Zone 8 – Gadchiroli'),
('Gadchiroli District (Other Areas)','Zone 9 – Korchi'),
('Gadchiroli District (Other Areas)','Zone 10 – Kurkheda'),
('Gadchiroli District (Other Areas)','Zone 11 – Mulchera'),
('Gadchiroli District (Other Areas)','Zone 12 – Sironcha'),
('Gondia District (Other Areas)','Zone 1 – Amgaon'),
('Gondia District (Other Areas)','Zone 2 – Arjuni Morgaon'),
('Gondia District (Other Areas)','Zone 3 – Deori'),
('Gondia District (Other Areas)','Zone 4 – Gondia'),
('Gondia District (Other Areas)','Zone 5 – Goregaon'),
('Gondia District (Other Areas)','Zone 6 – Sadak Arjuni'),
('Gondia District (Other Areas)','Zone 7 – Salekasa'),
('Gondia District (Other Areas)','Zone 8 – Tirora'),
('Hingoli District (Other Areas)','Zone 1 – Aundha Nagnath'),
('Hingoli District (Other Areas)','Zone 2 – Basmat'),
('Hingoli District (Other Areas)','Zone 3 – Hingoli'),
('Hingoli District (Other Areas)','Zone 4 – Kalamnuri'),
('Hingoli District (Other Areas)','Zone 5 – Sengaon'),
('Jalgaon District (Other Areas)','Zone 1 – Amalner'),
('Jalgaon District (Other Areas)','Zone 2 – Bhadgaon'),
('Jalgaon District (Other Areas)','Zone 3 – Bhusawal'),
('Jalgaon District (Other Areas)','Zone 4 – Bodwad'),
('Jalgaon District (Other Areas)','Zone 5 – Chalisgaon'),
('Jalgaon District (Other Areas)','Zone 6 – Chopda'),
('Jalgaon District (Other Areas)','Zone 7 – Dharangaon'),
('Jalgaon District (Other Areas)','Zone 8 – Erandol'),
('Jalgaon District (Other Areas)','Zone 9 – Jalgaon'),
('Jalgaon District (Other Areas)','Zone 10 – Jamner'),
('Jalgaon District (Other Areas)','Zone 11 – Muktainagar'),
('Jalgaon District (Other Areas)','Zone 12 – Pachora'),
('Jalgaon District (Other Areas)','Zone 13 – Parola'),
('Jalgaon District (Other Areas)','Zone 14 – Raver'),
('Jalgaon District (Other Areas)','Zone 15 – Yawal'),
('Jalna District (Other Areas)','Zone 1 – Ambad'),
('Jalna District (Other Areas)','Zone 2 – Badnapur'),
('Jalna District (Other Areas)','Zone 3 – Bhokardan'),
('Jalna District (Other Areas)','Zone 4 – Ghansawangi'),
('Jalna District (Other Areas)','Zone 5 – Jafrabad'),
('Jalna District (Other Areas)','Zone 6 – Jalna'),
('Jalna District (Other Areas)','Zone 7 – Mantha'),
('Jalna District (Other Areas)','Zone 8 – Partur'),
('Kolhapur District (Other Areas)','Zone 1 – Ajra'),
('Kolhapur District (Other Areas)','Zone 2 – Bavda'),
('Kolhapur District (Other Areas)','Zone 3 – Bhudargad'),
('Kolhapur District (Other Areas)','Zone 4 – Chandgad'),
('Kolhapur District (Other Areas)','Zone 5 – Gadhinglaj'),
('Kolhapur District (Other Areas)','Zone 6 – Hatkanangle'),
('Kolhapur District (Other Areas)','Zone 7 – Kagal'),
('Kolhapur District (Other Areas)','Zone 8 – Karveer'),
('Kolhapur District (Other Areas)','Zone 9 – Panhala'),
('Kolhapur District (Other Areas)','Zone 10 – Radhanagari'),
('Kolhapur District (Other Areas)','Zone 11 – Shahuwadi'),
('Kolhapur District (Other Areas)','Zone 12 – Shirol'),
('Latur District (Other Areas)','Zone 1 – Ahmadpur'),
('Latur District (Other Areas)','Zone 2 – Ausa'),
('Latur District (Other Areas)','Zone 3 – Chakur'),
('Latur District (Other Areas)','Zone 4 – Deoni'),
('Latur District (Other Areas)','Zone 5 – Jalkot'),
('Latur District (Other Areas)','Zone 6 – Latur'),
('Latur District (Other Areas)','Zone 7 – Nilanga'),
('Latur District (Other Areas)','Zone 8 – Renapur'),
('Latur District (Other Areas)','Zone 9 – Shirur Anantpal'),
('Latur District (Other Areas)','Zone 10 – Udgir'),
('Nagpur District (Other Areas)','Zone 1 – Bhiwapur'),
('Nagpur District (Other Areas)','Zone 2 – Hingna'),
('Nagpur District (Other Areas)','Zone 3 – Kalmeshwar'),
('Nagpur District (Other Areas)','Zone 4 – Kamptee'),
('Nagpur District (Other Areas)','Zone 5 – Katol'),
('Nagpur District (Other Areas)','Zone 6 – Kuhi'),
('Nagpur District (Other Areas)','Zone 7 – Mauda'),
('Nagpur District (Other Areas)','Zone 8 – Nagpur Rural'),
('Nagpur District (Other Areas)','Zone 9 – Nagpur Urban'),
('Nagpur District (Other Areas)','Zone 10 – Narkhed'),
('Nagpur District (Other Areas)','Zone 11 – Parseoni'),
('Nagpur District (Other Areas)','Zone 12 – Ramtek'),
('Nagpur District (Other Areas)','Zone 13 – Savner'),
('Nagpur District (Other Areas)','Zone 14 – Umred'),
('Nanded District (Other Areas)','Zone 1 – Ardhapur'),
('Nanded District (Other Areas)','Zone 2 – Bhokar'),
('Nanded District (Other Areas)','Zone 3 – Biloli'),
('Nanded District (Other Areas)','Zone 4 – Deglur'),
('Nanded District (Other Areas)','Zone 5 – Dharmabad'),
('Nanded District (Other Areas)','Zone 6 – Hadgaon'),
('Nanded District (Other Areas)','Zone 7 – Himayatnagar'),
('Nanded District (Other Areas)','Zone 8 – Kandhar'),
('Nanded District (Other Areas)','Zone 9 – Kinwat'),
('Nanded District (Other Areas)','Zone 10 – Loha'),
('Nanded District (Other Areas)','Zone 11 – Mahur'),
('Nanded District (Other Areas)','Zone 12 – Mudkhed'),
('Nanded District (Other Areas)','Zone 13 – Mukhed'),
('Nanded District (Other Areas)','Zone 14 – Naigaon'),
('Nanded District (Other Areas)','Zone 15 – Nanded'),
('Nanded District (Other Areas)','Zone 16 – Umri'),
('Nandurbar District (Other Areas)','Zone 1 – Akkalkuwa'),
('Nandurbar District (Other Areas)','Zone 2 – Akrani'),
('Nandurbar District (Other Areas)','Zone 3 – Nandurbar'),
('Nandurbar District (Other Areas)','Zone 4 – Navapur'),
('Nandurbar District (Other Areas)','Zone 5 – Shahada'),
('Nandurbar District (Other Areas)','Zone 6 – Taloda'),
('Nashik District (Other Areas)','Zone 1 – Baglan'),
('Nashik District (Other Areas)','Zone 2 – Chandwad'),
('Nashik District (Other Areas)','Zone 3 – Deola'),
('Nashik District (Other Areas)','Zone 4 – Dindori'),
('Nashik District (Other Areas)','Zone 5 – Igatpuri'),
('Nashik District (Other Areas)','Zone 6 – Kalwan'),
('Nashik District (Other Areas)','Zone 7 – Malegaon'),
('Nashik District (Other Areas)','Zone 8 – Nandgaon'),
('Nashik District (Other Areas)','Zone 9 – Nashik'),
('Nashik District (Other Areas)','Zone 10 – Niphad'),
('Nashik District (Other Areas)','Zone 11 – Peth'),
('Nashik District (Other Areas)','Zone 12 – Sinnar'),
('Nashik District (Other Areas)','Zone 13 – Surgana'),
('Nashik District (Other Areas)','Zone 14 – Trimbakeshwar'),
('Nashik District (Other Areas)','Zone 15 – Yevla'),
('Dharashiv District (Other Areas)','Zone 1 – Bhum'),
('Dharashiv District (Other Areas)','Zone 2 – Kalamb'),
('Dharashiv District (Other Areas)','Zone 3 – Lohara'),
('Dharashiv District (Other Areas)','Zone 4 – Dharashiv'),
('Dharashiv District (Other Areas)','Zone 5 – Paranda'),
('Dharashiv District (Other Areas)','Zone 6 – Tuljapur'),
('Dharashiv District (Other Areas)','Zone 7 – Umarga'),
('Dharashiv District (Other Areas)','Zone 8 – Washi'),
('Parbhani District (Other Areas)','Zone 1 – Gangakhed'),
('Parbhani District (Other Areas)','Zone 2 – Jintur'),
('Parbhani District (Other Areas)','Zone 3 – Manwath'),
('Parbhani District (Other Areas)','Zone 4 – Palam'),
('Parbhani District (Other Areas)','Zone 5 – Parbhani'),
('Parbhani District (Other Areas)','Zone 6 – Pathri'),
('Parbhani District (Other Areas)','Zone 7 – Purna'),
('Parbhani District (Other Areas)','Zone 8 – Sailu'),
('Parbhani District (Other Areas)','Zone 9 – Sonpeth'),
('Pune District (Other Areas)','Zone 1 – Ambegaon'),
('Pune District (Other Areas)','Zone 2 – Baramati'),
('Pune District (Other Areas)','Zone 3 – Bhor'),
('Pune District (Other Areas)','Zone 4 – Daund'),
('Pune District (Other Areas)','Zone 5 – Haveli'),
('Pune District (Other Areas)','Zone 6 – Indapur'),
('Pune District (Other Areas)','Zone 7 – Junnar'),
('Pune District (Other Areas)','Zone 8 – Khed'),
('Pune District (Other Areas)','Zone 9 – Maval'),
('Pune District (Other Areas)','Zone 10 – Mulshi'),
('Pune District (Other Areas)','Zone 11 – Pune City'),
('Pune District (Other Areas)','Zone 12 – Purandar'),
('Pune District (Other Areas)','Zone 13 – Shirur'),
('Pune District (Other Areas)','Zone 14 – Velhe'),
('Raigad District (Other Areas)','Zone 1 – Alibag'),
('Raigad District (Other Areas)','Zone 2 – Karjat'),
('Raigad District (Other Areas)','Zone 3 – Khalapur'),
('Raigad District (Other Areas)','Zone 4 – Mahad'),
('Raigad District (Other Areas)','Zone 5 – Mangaon'),
('Raigad District (Other Areas)','Zone 6 – Mhasla'),
('Raigad District (Other Areas)','Zone 7 – Murud'),
('Raigad District (Other Areas)','Zone 8 – Panvel'),
('Raigad District (Other Areas)','Zone 9 – Pen'),
('Raigad District (Other Areas)','Zone 10 – Poladpur'),
('Raigad District (Other Areas)','Zone 11 – Roha'),
('Raigad District (Other Areas)','Zone 12 – Shrivardhan'),
('Raigad District (Other Areas)','Zone 13 – Sudhagad'),
('Raigad District (Other Areas)','Zone 14 – Tala'),
('Raigad District (Other Areas)','Zone 15 – Uran'),
('Ratnagiri District (Other Areas)','Zone 1 – Chiplun'),
('Ratnagiri District (Other Areas)','Zone 2 – Dapoli'),
('Ratnagiri District (Other Areas)','Zone 3 – Guhagar'),
('Ratnagiri District (Other Areas)','Zone 4 – Khed'),
('Ratnagiri District (Other Areas)','Zone 5 – Lanja'),
('Ratnagiri District (Other Areas)','Zone 6 – Mandangad'),
('Ratnagiri District (Other Areas)','Zone 7 – Rajapur'),
('Ratnagiri District (Other Areas)','Zone 8 – Ratnagiri'),
('Ratnagiri District (Other Areas)','Zone 9 – Sangameshwar'),
('Sangli District (Other Areas)','Zone 1 – Atpadi'),
('Sangli District (Other Areas)','Zone 2 – Jat'),
('Sangli District (Other Areas)','Zone 3 – Kadegaon'),
('Sangli District (Other Areas)','Zone 4 – Kavathemahankal'),
('Sangli District (Other Areas)','Zone 5 – Khanapur'),
('Sangli District (Other Areas)','Zone 6 – Miraj'),
('Sangli District (Other Areas)','Zone 7 – Palus'),
('Sangli District (Other Areas)','Zone 8 – Shirala'),
('Sangli District (Other Areas)','Zone 9 – Tasgaon'),
('Sangli District (Other Areas)','Zone 10 – Walwa'),
('Satara District (Other Areas)','Zone 1 – Jaoli'),
('Satara District (Other Areas)','Zone 2 – Karad'),
('Satara District (Other Areas)','Zone 3 – Khandala'),
('Satara District (Other Areas)','Zone 4 – Khatav'),
('Satara District (Other Areas)','Zone 5 – Koregaon'),
('Satara District (Other Areas)','Zone 6 – Mahabaleshwar'),
('Satara District (Other Areas)','Zone 7 – Man'),
('Satara District (Other Areas)','Zone 8 – Patan'),
('Satara District (Other Areas)','Zone 9 – Phaltan'),
('Satara District (Other Areas)','Zone 10 – Satara'),
('Satara District (Other Areas)','Zone 11 – Wai'),
('Sindhudurg District (Other Areas)','Zone 1 – Devgad'),
('Sindhudurg District (Other Areas)','Zone 2 – Dodamarg'),
('Sindhudurg District (Other Areas)','Zone 3 – Kankavli'),
('Sindhudurg District (Other Areas)','Zone 4 – Kudal'),
('Sindhudurg District (Other Areas)','Zone 5 – Malvan'),
('Sindhudurg District (Other Areas)','Zone 6 – Sawantwadi'),
('Sindhudurg District (Other Areas)','Zone 7 – Vaibhavwadi'),
('Sindhudurg District (Other Areas)','Zone 8 – Vengurla'),
('Solapur District (Other Areas)','Zone 1 – Akkalkot'),
('Solapur District (Other Areas)','Zone 2 – Barshi'),
('Solapur District (Other Areas)','Zone 3 – Karmala'),
('Solapur District (Other Areas)','Zone 4 – Madha'),
('Solapur District (Other Areas)','Zone 5 – Malshiras'),
('Solapur District (Other Areas)','Zone 6 – Mangalvedhe'),
('Solapur District (Other Areas)','Zone 7 – Mohol'),
('Solapur District (Other Areas)','Zone 8 – Pandharpur'),
('Solapur District (Other Areas)','Zone 9 – Sangole'),
('Solapur District (Other Areas)','Zone 10 – Solapur North'),
('Solapur District (Other Areas)','Zone 11 – Solapur South'),
('Thane District (Other Areas)','Zone 1 – Ambarnath'),
('Thane District (Other Areas)','Zone 2 – Bhiwandi'),
('Thane District (Other Areas)','Zone 3 – Kalyan'),
('Thane District (Other Areas)','Zone 4 – Murbad'),
('Thane District (Other Areas)','Zone 5 – Shahapur'),
('Thane District (Other Areas)','Zone 6 – Thane'),
('Thane District (Other Areas)','Zone 7 – Ulhasnagar'),
('Palghar District (Other Areas)','Zone 1 – Dahanu'),
('Palghar District (Other Areas)','Zone 2 – Jawhar'),
('Palghar District (Other Areas)','Zone 3 – Mokhada'),
('Palghar District (Other Areas)','Zone 4 – Palghar'),
('Palghar District (Other Areas)','Zone 5 – Talasari'),
('Palghar District (Other Areas)','Zone 6 – Vada'),
('Palghar District (Other Areas)','Zone 7 – Vasai'),
('Palghar District (Other Areas)','Zone 8 – Vikramgad'),
('Wardha District (Other Areas)','Zone 1 – Arvi'),
('Wardha District (Other Areas)','Zone 2 – Ashti'),
('Wardha District (Other Areas)','Zone 3 – Deoli'),
('Wardha District (Other Areas)','Zone 4 – Hinganghat'),
('Wardha District (Other Areas)','Zone 5 – Karanja'),
('Wardha District (Other Areas)','Zone 6 – Samudrapur'),
('Wardha District (Other Areas)','Zone 7 – Seloo'),
('Wardha District (Other Areas)','Zone 8 – Wardha'),
('Washim District (Other Areas)','Zone 1 – Karanja'),
('Washim District (Other Areas)','Zone 2 – Malegaon'),
('Washim District (Other Areas)','Zone 3 – Mangrulpir'),
('Washim District (Other Areas)','Zone 4 – Manora'),
('Washim District (Other Areas)','Zone 5 – Risod'),
('Washim District (Other Areas)','Zone 6 – Washim'),
('Yavatmal District (Other Areas)','Zone 1 – Arni'),
('Yavatmal District (Other Areas)','Zone 2 – Babulgaon'),
('Yavatmal District (Other Areas)','Zone 3 – Darwha'),
('Yavatmal District (Other Areas)','Zone 4 – Digras'),
('Yavatmal District (Other Areas)','Zone 5 – Ghatanji'),
('Yavatmal District (Other Areas)','Zone 6 – Kalamb'),
('Yavatmal District (Other Areas)','Zone 7 – Kelapur'),
('Yavatmal District (Other Areas)','Zone 8 – Mahagaon'),
('Yavatmal District (Other Areas)','Zone 9 – Maregaon'),
('Yavatmal District (Other Areas)','Zone 10 – Ner'),
('Yavatmal District (Other Areas)','Zone 11 – Pusad'),
('Yavatmal District (Other Areas)','Zone 12 – Ralegaon'),
('Yavatmal District (Other Areas)','Zone 13 – Umarkhed'),
('Yavatmal District (Other Areas)','Zone 14 – Wani'),
('Yavatmal District (Other Areas)','Zone 15 – Yavatmal'),
('Yavatmal District (Other Areas)','Zone 16 – Zari Jamani')
on conflict do nothing;

-- Districts have up to 15 zones, so tracking codes may now contain Z10-Z15
alter table public.complaints drop constraint if exists complaints_valid;
alter table public.complaints add constraint complaints_valid check (
  tracking_code ~ '^WW-[A-Za-z0-9]{1,8}-Z[0-9X]{1,2}-[0-9]{4,6}$'
  and status in ('Pending','In Progress','Resolved')
  and category in ('Garbage overflow','Missed collection','Illegal dumping','Broken / damaged bin','Waste segregation violation','Public litter','Construction debris','E-waste','Medical waste','Other')
  and length(description) between 3 and 2000 and length(location) between 2 and 300
  and (reporter_name is null or length(reporter_name) <= 100)
  and (photo_url is null or photo_url like 'https://%.supabase.co/storage/v1/object/public/waste-photos/%')
) not valid;
drop policy if exists "Public can upload waste photos" on storage.objects;
create policy "Public can upload waste photos" on storage.objects for insert to anon, authenticated
with check (bucket_id = 'waste-photos' and name ~ '^WW-[A-Za-z0-9]{1,8}-Z[0-9X]{1,2}-[0-9]{4,6}\.(jpg|png|webp)$');


-- ======================== v5 geotag + access requests ========================
-- WasteWatch v5: geo-tagged photos + officer access requests. Run ONCE in SQL Editor (after v2, v3, v4). Safe to re-run.

-- 1. Geo-tag fields saved with every report
alter table public.complaints add column if not exists lat double precision;
alter table public.complaints add column if not exists lng double precision;
alter table public.complaints add column if not exists accuracy_m real;
alter table public.complaints add column if not exists captured_at timestamptz;
alter table public.complaints add column if not exists photo_source text;
alter table public.complaints drop constraint if exists complaints_geo_valid;
alter table public.complaints add constraint complaints_geo_valid check (
  (lat is null or lat between 6 and 38) and (lng is null or lng between 67 and 98)
  and (accuracy_m is null or accuracy_m between 0 and 100000)
  and (photo_source is null or photo_source in ('camera','gallery'))) not valid;
grant insert (lat, lng, accuracy_m, captured_at, photo_source) on public.complaints to anon, authenticated;
grant select (lat, lng, accuracy_m, captured_at, photo_source) on public.complaints to anon, authenticated;

drop view if exists public.public_complaints;
create view public.public_complaints with (security_invoker = true) as
select id, tracking_code, title, description, category, location, city, corporation, zone, reporter_name, photo_url, status, created_at,
       lat, lng, accuracy_m, captured_at, photo_source
from public.complaints;
grant select on public.public_complaints to anon, authenticated;

-- 2. Municipal offices ask for access (instead of signing up). You read them in Table Editor > access_requests,
--    verify the office, then send them their Corporation ID + access code.
create table if not exists public.access_requests(
  id bigint generated always as identity primary key,
  corporation text not null references public.corporations(name),
  officer_name text not null check (length(officer_name) between 3 and 100),
  contact text not null check (length(contact) between 5 and 100),
  status text not null default 'new',
  created_at timestamptz not null default now());
alter table public.access_requests enable row level security;
drop policy if exists "Anyone can request access" on public.access_requests;
create policy "Anyone can request access" on public.access_requests for insert to anon, authenticated with check (status = 'new');
revoke all on public.access_requests from anon, authenticated;
grant insert (corporation, officer_name, contact) on public.access_requests to anon, authenticated;

