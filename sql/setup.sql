-- ============================================================
-- CVQAIS DATABASE SETUP (safe to re-run)
-- Jalankan di: Supabase Dashboard → SQL Editor → New Query
-- ============================================================

-- ============================================================
-- 1. TABEL: site_settings
-- ============================================================
create table if not exists site_settings (
  id              int primary key default 1,
  site_name       text default 'CVQais',
  seo_title       text default 'CVQais - Portfolio',
  seo_description text default 'Portfolio of Qais Yudha – Web Developer',
  hero_title      text default 'Halo, Saya Qais! 👋',
  hero_description text default 'Seorang pengembang web yang senang membangun sesuatu yang bermanfaat.',
  hero_image      text,
  site_logo       text,
  github_url      text default 'https://github.com/QaisYudha-Pr',
  linkedin_url    text,
  twitter_url     text,
  updated_at      timestamptz default now()
);

-- Tambah kolom baru jika tabel lama belum punya (aman jika sudah ada)
alter table site_settings add column if not exists seo_title       text default 'CVQais - Portfolio';
alter table site_settings add column if not exists seo_description text default 'Portfolio of Qais Yudha – Web Developer';
alter table site_settings add column if not exists site_logo       text;
alter table site_settings add column if not exists hero_image      text;
alter table site_settings add column if not exists site_name       text default 'CVQais';
alter table site_settings add column if not exists updated_at      timestamptz default now();

alter table site_settings enable row level security;

do $$ begin
  if not exists (select 1 from pg_policies where tablename='site_settings' and policyname='site_settings: public read') then
    create policy "site_settings: public read" on site_settings for select using (true);
  end if;
  if not exists (select 1 from pg_policies where tablename='site_settings' and policyname='site_settings: auth update') then
    create policy "site_settings: auth update" on site_settings for update using (auth.role() = 'authenticated');
  end if;
  if not exists (select 1 from pg_policies where tablename='site_settings' and policyname='site_settings: auth insert') then
    create policy "site_settings: auth insert" on site_settings for insert with check (auth.role() = 'authenticated');
  end if;
end $$;

-- Data default – tidak menimpa jika sudah ada
insert into site_settings (id, site_name, seo_title, seo_description, hero_title, hero_description, github_url)
values (
  1, 'CVQais', 'CVQais - Portfolio', 'Portfolio of Qais Yudha – Web Developer',
  'Halo, Saya Qais! 👋',
  'Seorang pengembang web yang senang membangun sesuatu yang bermanfaat.',
  'https://github.com/QaisYudha-Pr'
)
on conflict (id) do nothing;


-- ============================================================
-- 2. TABEL: projects
-- ============================================================
create table if not exists projects (
  id          bigserial primary key,
  title       text not null,
  slug        text unique not null,
  description text,
  content     text,
  image       text,
  tags        text[],
  link        text,
  created_at  timestamptz default now(),
  updated_at  timestamptz default now()
);

alter table projects enable row level security;

do $$ begin
  if not exists (select 1 from pg_policies where tablename='projects' and policyname='projects: public read') then
    create policy "projects: public read" on projects for select using (true);
  end if;
  if not exists (select 1 from pg_policies where tablename='projects' and policyname='projects: auth insert') then
    create policy "projects: auth insert" on projects for insert with check (auth.role() = 'authenticated');
  end if;
  if not exists (select 1 from pg_policies where tablename='projects' and policyname='projects: auth update') then
    create policy "projects: auth update" on projects for update using (auth.role() = 'authenticated');
  end if;
  if not exists (select 1 from pg_policies where tablename='projects' and policyname='projects: auth delete') then
    create policy "projects: auth delete" on projects for delete using (auth.role() = 'authenticated');
  end if;
end $$;

-- Trigger updated_at
create or replace function update_updated_at()
returns trigger as $$
begin
  new.updated_at = now();
  return new;
end;
$$ language plpgsql;

drop trigger if exists projects_updated_at on projects;
create trigger projects_updated_at
  before update on projects
  for each row execute function update_updated_at();

-- Contoh data
insert into projects (title, slug, description, tags, link)
values (
  'Portfolio CVQais',
  'portfolio-cvqais',
  'Website portfolio berbasis Nuxt 3 + Supabase dengan fitur CMS admin.',
  array['nuxt', 'vue', 'supabase', 'typescript'],
  'https://github.com/QaisYudha-Pr'
)
on conflict (slug) do nothing;


-- ============================================================
-- 3. TABEL: articles
-- ============================================================
create table if not exists articles (
  id          bigserial primary key,
  title       text not null,
  slug        text unique not null,
  content     text,
  thumbnail   text,
  created_at  timestamptz default now(),
  updated_at  timestamptz default now()
);

alter table articles enable row level security;

do $$ begin
  if not exists (select 1 from pg_policies where tablename='articles' and policyname='articles: public read') then
    create policy "articles: public read" on articles for select using (true);
  end if;
  if not exists (select 1 from pg_policies where tablename='articles' and policyname='articles: auth insert') then
    create policy "articles: auth insert" on articles for insert with check (auth.role() = 'authenticated');
  end if;
  if not exists (select 1 from pg_policies where tablename='articles' and policyname='articles: auth update') then
    create policy "articles: auth update" on articles for update using (auth.role() = 'authenticated');
  end if;
  if not exists (select 1 from pg_policies where tablename='articles' and policyname='articles: auth delete') then
    create policy "articles: auth delete" on articles for delete using (auth.role() = 'authenticated');
  end if;
end $$;

drop trigger if exists articles_updated_at on articles;
create trigger articles_updated_at
  before update on articles
  for each row execute function update_updated_at();


-- ============================================================
-- 4. STORAGE BUCKETS (public)
-- ============================================================
insert into storage.buckets (id, name, public)
values ('projects', 'projects', true)
on conflict (id) do update set public = true;

insert into storage.buckets (id, name, public)
values ('avatars', 'avatars', true)
on conflict (id) do update set public = true;

insert into storage.buckets (id, name, public)
values ('articles', 'articles', true)
on conflict (id) do update set public = true;

-- Storage policies
do $$ begin
  if not exists (select 1 from pg_policies where tablename='objects' and policyname='storage projects: public read') then
    create policy "storage projects: public read" on storage.objects for select using (bucket_id = 'projects');
  end if;
  if not exists (select 1 from pg_policies where tablename='objects' and policyname='storage projects: auth upload') then
    create policy "storage projects: auth upload" on storage.objects for insert with check (bucket_id = 'projects' and auth.role() = 'authenticated');
  end if;
  if not exists (select 1 from pg_policies where tablename='objects' and policyname='storage projects: auth delete') then
    create policy "storage projects: auth delete" on storage.objects for delete using (bucket_id = 'projects' and auth.role() = 'authenticated');
  end if;
  if not exists (select 1 from pg_policies where tablename='objects' and policyname='storage avatars: public read') then
    create policy "storage avatars: public read" on storage.objects for select using (bucket_id = 'avatars');
  end if;
  if not exists (select 1 from pg_policies where tablename='objects' and policyname='storage avatars: auth upload') then
    create policy "storage avatars: auth upload" on storage.objects for insert with check (bucket_id = 'avatars' and auth.role() = 'authenticated');
  end if;
  if not exists (select 1 from pg_policies where tablename='objects' and policyname='storage articles: public read') then
    create policy "storage articles: public read" on storage.objects for select using (bucket_id = 'articles');
  end if;
  if not exists (select 1 from pg_policies where tablename='objects' and policyname='storage articles: auth upload') then
    create policy "storage articles: auth upload" on storage.objects for insert with check (bucket_id = 'articles' and auth.role() = 'authenticated');
  end if;
  if not exists (select 1 from pg_policies where tablename='objects' and policyname='storage articles: auth delete') then
    create policy "storage articles: auth delete" on storage.objects for delete using (bucket_id = 'articles' and auth.role() = 'authenticated');
  end if;
end $$;


-- ============================================================
-- SELESAI ✅  (aman dijalankan berulang kali)
-- ============================================================
