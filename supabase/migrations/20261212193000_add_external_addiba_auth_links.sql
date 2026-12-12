-- Maps a verified ADDIBA identity to its private Finance-side shadow auth user.
-- Finance keeps its existing foreign keys and internal UUIDs; end users never receive
-- or authenticate with the shadow credentials.
create table if not exists identity.external_auth_links (
  provider_project_id text not null,
  external_user_id uuid not null,
  finance_user_id uuid not null references auth.users(id) on delete cascade,
  external_email text not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint external_auth_links_pkey primary key (provider_project_id, external_user_id),
  constraint external_auth_links_finance_user_id_key unique (finance_user_id)
);

alter table identity.external_auth_links enable row level security;

revoke all on table identity.external_auth_links from public, anon, authenticated;
grant all on table identity.external_auth_links to service_role;

comment on table identity.external_auth_links is
  'Server-only mapping from a verified external ADDIBA Auth user to its Finance internal auth user. Never expose to client roles.';
