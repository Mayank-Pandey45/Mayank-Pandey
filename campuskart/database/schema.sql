-- CampusKart | PostgreSQL / Supabase schema
-- Academic DBMS project. Run in a fresh PostgreSQL database.
create extension if not exists pgcrypto;

create type public.listing_status as enum ('active','reserved','sold','removed');
create type public.item_condition as enum ('new','like_new','good','fair');
create type public.notice_type as enum ('lost','found');
create type public.notice_status as enum ('open','resolved','closed');
create type public.order_status as enum ('requested','accepted','rejected','completed','cancelled');

create table public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name varchar(100) not null,
  student_email varchar(255) unique not null,
  college_name varchar(160) not null,
  campus_location varchar(120),
  avatar_url text,
  created_at timestamptz not null default now()
);

create table public.categories (
  id smallserial primary key,
  name varchar(60) unique not null,
  description varchar(200)
);

create table public.listings (
  id uuid primary key default gen_random_uuid(),
  seller_id uuid not null references public.profiles(id) on delete cascade,
  category_id smallint not null references public.categories(id),
  title varchar(140) not null,
  description text not null,
  price numeric(10,2) not null check (price > 0),
  item_condition public.item_condition not null,
  pickup_location varchar(160) not null,
  image_url text,
  status public.listing_status not null default 'active',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.purchase_requests (
  id uuid primary key default gen_random_uuid(),
  listing_id uuid not null references public.listings(id),
  buyer_id uuid not null references public.profiles(id),
  seller_id uuid not null references public.profiles(id),
  message varchar(500),
  status public.order_status not null default 'requested',
  created_at timestamptz not null default now(),
  check (buyer_id <> seller_id),
  unique (listing_id, buyer_id)
);

create table public.orders (
  id uuid primary key default gen_random_uuid(),
  request_id uuid not null unique references public.purchase_requests(id),
  total_amount numeric(10,2) not null check (total_amount >= 0),
  status public.order_status not null default 'accepted',
  meetup_location varchar(160),
  created_at timestamptz not null default now()
);

create table public.lost_found_reports (
  id uuid primary key default gen_random_uuid(),
  reporter_id uuid not null references public.profiles(id) on delete cascade,
  report_type public.notice_type not null,
  item_name varchar(140) not null,
  description text,
  location varchar(160) not null,
  incident_time timestamptz,
  image_url text,
  status public.notice_status not null default 'open',
  created_at timestamptz not null default now()
);

create table public.saved_listings (
  user_id uuid not null references public.profiles(id) on delete cascade,
  listing_id uuid not null references public.listings(id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key(user_id, listing_id)
);

create table public.reviews (
  id uuid primary key default gen_random_uuid(),
  reviewer_id uuid not null references public.profiles(id),
  reviewed_user_id uuid not null references public.profiles(id),
  request_id uuid not null references public.purchase_requests(id),
  rating smallint not null check (rating between 1 and 5),
  comment varchar(500),
  created_at timestamptz not null default now(),
  check (reviewer_id <> reviewed_user_id),
  unique(reviewer_id, request_id)
);

create index idx_listings_category_status on public.listings(category_id, status);
create index idx_listings_price on public.listings(price) where status='active';
create index idx_listings_seller on public.listings(seller_id);
create index idx_listings_created on public.listings(created_at desc);
create index idx_reports_type_status on public.lost_found_reports(report_type, status);
create index idx_purchase_requests_seller on public.purchase_requests(seller_id, status);

insert into public.categories(name,description) values
 ('Tech','Phones, accessories and electronics'),
 ('Study','Calculators and stationery'),
 ('Books','Textbooks and reference books'),
 ('Accessories','Watches, bags and daily essentials'),
 ('Hostel','Room and hostel essentials')
on conflict(name) do nothing;

-- RLS: enable row-level protection on every exposed table.
alter table public.profiles enable row level security;
alter table public.categories enable row level security;
alter table public.listings enable row level security;
alter table public.purchase_requests enable row level security;
alter table public.orders enable row level security;
alter table public.lost_found_reports enable row level security;
alter table public.saved_listings enable row level security;
alter table public.reviews enable row level security;

create policy "Profiles are visible to campus users" on public.profiles for select to authenticated using (true);
create policy "Users create own profile" on public.profiles for insert to authenticated with check ((select auth.uid())=id);
create policy "Users update own profile" on public.profiles for update to authenticated using ((select auth.uid())=id) with check ((select auth.uid())=id);
create policy "Categories readable by campus users" on public.categories for select to authenticated using (true);
create policy "Active listings readable" on public.listings for select to authenticated using (status='active' or seller_id=(select auth.uid()));
create policy "Users create own listings" on public.listings for insert to authenticated with check (seller_id=(select auth.uid()));
create policy "Sellers update own listings" on public.listings for update to authenticated using (seller_id=(select auth.uid())) with check (seller_id=(select auth.uid()));
create policy "Sellers delete own listings" on public.listings for delete to authenticated using (seller_id=(select auth.uid()));
create policy "Buyers and sellers view requests" on public.purchase_requests for select to authenticated using (buyer_id=(select auth.uid()) or seller_id=(select auth.uid()));
create policy "Buyers create own requests" on public.purchase_requests for insert to authenticated with check (buyer_id=(select auth.uid()) and buyer_id<>seller_id);
create policy "Buyer or seller update request" on public.purchase_requests for update to authenticated using (buyer_id=(select auth.uid()) or seller_id=(select auth.uid())) with check (buyer_id=(select auth.uid()) or seller_id=(select auth.uid()));
create policy "Order participants view orders" on public.orders for select to authenticated using (exists(select 1 from public.purchase_requests r where r.id=request_id and (r.buyer_id=(select auth.uid()) or r.seller_id=(select auth.uid()))));
create policy "Reporters create own reports" on public.lost_found_reports for insert to authenticated with check (reporter_id=(select auth.uid()));
create policy "Open reports visible" on public.lost_found_reports for select to authenticated using (status='open' or reporter_id=(select auth.uid()));
create policy "Reporters update own reports" on public.lost_found_reports for update to authenticated using (reporter_id=(select auth.uid())) with check (reporter_id=(select auth.uid()));
create policy "Users manage own saved listings" on public.saved_listings for all to authenticated using (user_id=(select auth.uid())) with check (user_id=(select auth.uid()));
create policy "Reviews visible to campus users" on public.reviews for select to authenticated using (true);
create policy "Users create own reviews" on public.reviews for insert to authenticated with check (reviewer_id=(select auth.uid()));

-- Useful DBMS queries for viva:
-- 1. Listings with category and seller details
-- select l.title,l.price,c.name as category,p.full_name as seller from listings l join categories c on c.id=l.category_id join profiles p on p.id=l.seller_id where l.status='active';
-- 2. Count listings per category
-- select c.name,count(l.id) from categories c left join listings l on l.category_id=c.id group by c.name order by count(l.id) desc;
-- 3. Purchase request history for a student
-- select r.id,l.title,r.status,r.created_at from purchase_requests r join listings l on l.id=r.listing_id where r.buyer_id='YOUR-USER-UUID' order by r.created_at desc;
-- 4. Lost/found board
-- select report_type,item_name,location,created_at from lost_found_reports where status='open' order by created_at desc;
-- 5. Seller sales summary
-- select seller_id,count(*) as requests,sum(l.price) as requested_value from purchase_requests r join listings l on l.id=r.listing_id where r.status in ('accepted','completed') group by seller_id;
