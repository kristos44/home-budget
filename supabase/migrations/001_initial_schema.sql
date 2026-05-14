-- ─── Tables ───────────────────────────────────────────────────────────────────

create table households (
  id          uuid primary key default gen_random_uuid(),
  name        text not null,
  payday_day  smallint not null default 1 check (payday_day between 1 and 31),
  created_at  timestamptz default now()
);

create table household_members (
  id           uuid primary key default gen_random_uuid(),
  household_id uuid not null references households(id) on delete cascade,
  user_id      uuid not null references auth.users(id) on delete cascade,
  created_at   timestamptz default now(),
  unique(user_id)
);

-- parent_id null = top-level category; non-null = subcategory
create table categories (
  id           uuid primary key default gen_random_uuid(),
  household_id uuid not null references households(id) on delete cascade,
  parent_id    uuid references categories(id) on delete cascade,
  name         text not null,
  icon         text,
  color        text,
  budget_amount numeric(10,2) not null default 0,
  sort_order   smallint not null default 0,
  created_at   timestamptz default now()
);

create table expenses (
  id             uuid primary key default gen_random_uuid(),
  household_id   uuid not null references households(id) on delete cascade,
  category_id    uuid not null references categories(id) on delete restrict,
  subcategory_id uuid references categories(id) on delete set null,
  amount         numeric(10,2) not null check (amount > 0),
  label          text,
  period_start   date not null,
  created_by     uuid not null references auth.users(id),
  created_at     timestamptz default now()
);

-- ─── Indexes ──────────────────────────────────────────────────────────────────

create index on expenses(household_id, period_start);
create index on expenses(category_id);
create index on categories(household_id, parent_id);

-- ─── RLS ──────────────────────────────────────────────────────────────────────

alter table households        enable row level security;
alter table household_members enable row level security;
alter table categories        enable row level security;
alter table expenses          enable row level security;

-- Helper: returns the calling user's household_id
create or replace function my_household_id()
returns uuid language sql stable as $$
  select household_id from household_members where user_id = auth.uid() limit 1;
$$;

create policy "members only" on households
  for all using (id = my_household_id());

create policy "members only" on household_members
  for all using (household_id = my_household_id());

create policy "members only" on categories
  for all using (household_id = my_household_id());

create policy "members only" on expenses
  for all using (household_id = my_household_id());

-- ─── Default categories seed ──────────────────────────────────────────────────

-- Called once after a new household is created
create or replace function seed_default_categories(p_household_id uuid)
returns void language plpgsql as $$
declare
  codzienne_id uuid;
begin
  insert into categories (household_id, name, icon, color, budget_amount, sort_order)
  values
    (p_household_id, 'Codzienne', 'cart',   '#F97316', 2000, 0),
    (p_household_id, 'Mąż',      'person',  '#3B82F6', 1000, 1),
    (p_household_id, 'Żona',     'person',  '#EC4899', 1000, 2),
    (p_household_id, 'Extra',    'star',    '#8B5CF6',  500, 3);

  select id into codzienne_id
  from categories
  where household_id = p_household_id and name = 'Codzienne';

  insert into categories (household_id, parent_id, name, icon, color, budget_amount, sort_order)
  values
    (p_household_id, codzienne_id, 'Życie',     'home',   '#F97316', 0, 0),
    (p_household_id, codzienne_id, 'Transport', 'car',    '#F97316', 0, 1),
    (p_household_id, codzienne_id, 'Atrakcje',  'ticket', '#F97316', 0, 2),
    (p_household_id, codzienne_id, 'Inne',      'more',   '#F97316', 0, 3);
end;
$$;
