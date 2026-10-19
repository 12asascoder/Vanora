-- Schema only. This file does not insert plants, diseases, cures, or users.

create table public.profiles (
    id uuid primary key references auth.users (id) on delete cascade,
    display_name text not null default '',
    created_at timestamptz not null default now()
);

create table public.sources (
    id uuid primary key default gen_random_uuid(),
    name text not null,
    url text not null,
    licence text not null,
    retrieved_at timestamptz not null default now(),
    constraint sources_url_not_blank check (length(trim(url)) > 0),
    constraint sources_licence_not_blank check (length(trim(licence)) > 0)
);

create table public.species (
    id uuid primary key default gen_random_uuid(),
    scientific_name text not null,
    common_name text not null default '',
    source_id uuid not null references public.sources (id),
    unique (scientific_name, source_id)
);

create table public.diseases (
    id uuid primary key default gen_random_uuid(),
    name text not null,
    species_id uuid references public.species (id),
    source_id uuid not null references public.sources (id)
);

create table public.symptoms (
    id uuid primary key default gen_random_uuid(),
    disease_id uuid not null references public.diseases (id) on delete cascade,
    description text not null,
    source_id uuid not null references public.sources (id)
);

create table public.cures (
    id uuid primary key default gen_random_uuid(),
    disease_id uuid not null references public.diseases (id) on delete cascade,
    summary text not null,
    source_id uuid not null references public.sources (id)
);

create table public.cure_steps (
    id uuid primary key default gen_random_uuid(),
    cure_id uuid not null references public.cures (id) on delete cascade,
    step_order integer not null,
    title text not null,
    detail text not null,
    source_id uuid not null references public.sources (id),
    unique (cure_id, step_order)
);

create table public.gardens (
    id uuid primary key default gen_random_uuid(),
    user_id uuid not null references public.profiles (id) on delete cascade,
    name text not null,
    created_at timestamptz not null default now()
);

create table public.plants (
    id uuid primary key default gen_random_uuid(),
    user_id uuid not null references public.profiles (id) on delete cascade,
    garden_id uuid not null references public.gardens (id) on delete cascade,
    species_id uuid references public.species (id),
    display_name text not null,
    room text not null default '',
    created_at timestamptz not null default now()
);

create table public.diagnoses (
    id uuid primary key default gen_random_uuid(),
    user_id uuid not null references public.profiles (id) on delete cascade,
    plant_id uuid references public.plants (id) on delete set null,
    notes text not null default '',
    plant_name text not null default '',
    disease_name text not null default '',
    confidence double precision not null,
    is_unsure boolean not null,
    explanation text not null default '',
    created_at timestamptz not null default now()
);

create table public.diagnosis_images (
    id uuid primary key default gen_random_uuid(),
    diagnosis_id uuid not null references public.diagnoses (id) on delete cascade,
    user_id uuid not null references public.profiles (id) on delete cascade,
    storage_path text not null,
    created_at timestamptz not null default now()
);

create table public.recovery_plans (
    id uuid primary key default gen_random_uuid(),
    user_id uuid not null references public.profiles (id) on delete cascade,
    diagnosis_id uuid not null references public.diagnoses (id) on delete cascade,
    total_days integer not null,
    created_at timestamptz not null default now()
);

create table public.care_tasks (
    id uuid primary key default gen_random_uuid(),
    plan_id uuid not null references public.recovery_plans (id) on delete cascade,
    user_id uuid not null references public.profiles (id) on delete cascade,
    title text not null,
    detail text not null,
    source_name text not null,
    source_url text not null,
    day_index integer not null,
    is_done boolean not null default false,
    constraint care_tasks_source_not_blank check (
        length(trim(source_name)) > 0 and length(trim(source_url)) > 0
    )
);

create table public.task_logs (
    id uuid primary key default gen_random_uuid(),
    task_id uuid not null references public.care_tasks (id) on delete cascade,
    user_id uuid not null references public.profiles (id) on delete cascade,
    note text not null default '',
    created_at timestamptz not null default now()
);

create table public.progress_photos (
    id uuid primary key default gen_random_uuid(),
    plan_id uuid not null references public.recovery_plans (id) on delete cascade,
    user_id uuid not null references public.profiles (id) on delete cascade,
    storage_path text not null,
    day_label text not null,
    created_at timestamptz not null default now()
);

alter table public.profiles enable row level security;
alter table public.sources enable row level security;
alter table public.species enable row level security;
alter table public.diseases enable row level security;
alter table public.symptoms enable row level security;
alter table public.cures enable row level security;
alter table public.cure_steps enable row level security;
alter table public.gardens enable row level security;
alter table public.plants enable row level security;
alter table public.diagnoses enable row level security;
alter table public.diagnosis_images enable row level security;
alter table public.recovery_plans enable row level security;
alter table public.care_tasks enable row level security;
alter table public.task_logs enable row level security;
alter table public.progress_photos enable row level security;

create policy profiles_own on public.profiles
    for all using (id = auth.uid()) with check (id = auth.uid());

create policy sources_read on public.sources
    for select to authenticated using (true);

create policy species_read on public.species
    for select to authenticated using (true);

create policy diseases_read on public.diseases
    for select to authenticated using (true);

create policy symptoms_read on public.symptoms
    for select to authenticated using (true);

create policy cures_read on public.cures
    for select to authenticated using (true);

create policy cure_steps_read on public.cure_steps
    for select to authenticated using (true);

create policy gardens_own on public.gardens
    for all using (user_id = auth.uid()) with check (user_id = auth.uid());

create policy plants_own on public.plants
    for all using (user_id = auth.uid()) with check (user_id = auth.uid());

create policy diagnoses_own on public.diagnoses
    for all using (user_id = auth.uid()) with check (user_id = auth.uid());

create policy diagnosis_images_own on public.diagnosis_images
    for all using (user_id = auth.uid()) with check (user_id = auth.uid());

create policy recovery_plans_own on public.recovery_plans
    for all using (user_id = auth.uid()) with check (user_id = auth.uid());

create policy care_tasks_own on public.care_tasks
    for all using (user_id = auth.uid()) with check (user_id = auth.uid());

create policy task_logs_own on public.task_logs
    for all using (user_id = auth.uid()) with check (user_id = auth.uid());

create policy progress_photos_own on public.progress_photos
    for all using (user_id = auth.uid()) with check (user_id = auth.uid());

insert into storage.buckets (id, name, public)
values ('plant-photos', 'plant-photos', false)
on conflict (id) do nothing;

insert into storage.buckets (id, name, public)
values ('progress-photos', 'progress-photos', false)
on conflict (id) do nothing;

create policy plant_photos_own on storage.objects
    for all to authenticated
    using (
        bucket_id = 'plant-photos'
        and (storage.foldername(name))[1] = auth.uid()::text
    )
    with check (
        bucket_id = 'plant-photos'
        and (storage.foldername(name))[1] = auth.uid()::text
    );

create policy progress_photos_storage_own on storage.objects
    for all to authenticated
    using (
        bucket_id = 'progress-photos'
        and (storage.foldername(name))[1] = auth.uid()::text
    )
    with check (
        bucket_id = 'progress-photos'
        and (storage.foldername(name))[1] = auth.uid()::text
    );
