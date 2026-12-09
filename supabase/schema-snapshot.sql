-- SCHEMA SNAPSHOT GENERATED FROM LIVE ADDIBA-FINANCE DATABASE
-- Captured: 2026-12-09 UTC
-- Project: rmowhbhemspyrgyonwag (PostgreSQL 17)
-- IMPORTANT: Reference snapshot only; NOT a migration for an existing database.
-- It does not replace the 20 original migration scripts or a tested restore.
-- Review Supabase-managed dependencies, extensions, auth/storage schemas, owners,
-- sequences, grants, policies, settings and secrets before restoring in isolation.
create schema if not exists audit;
create schema if not exists compliance;
create schema if not exists finance;
create schema if not exists identity;
create schema if not exists payments;

-- TABLES AND CONSTRAINTS
create table audit.events (
  id bigint generated always as identity not null,
  actor_user_id uuid,
  event_type text not null,
  entity_schema text not null,
  entity_name text not null,
  entity_id text,
  request_id text,
  event_data jsonb default '{}'::jsonb not null,
  created_at timestamp with time zone default now() not null,
  constraint events_actor_user_id_fkey FOREIGN KEY (actor_user_id) REFERENCES auth.users(id) ON DELETE RESTRICT,
  constraint events_pkey PRIMARY KEY (id)
);

create table audit.idempotency_keys (
  id uuid default gen_random_uuid() not null,
  scope text not null,
  idempotency_key text not null,
  request_hash text not null,
  response_status text default 'processing'::text not null,
  response_data jsonb,
  created_at timestamp with time zone default now() not null,
  expires_at timestamp with time zone,
  constraint idempotency_keys_pkey PRIMARY KEY (id),
  constraint idempotency_keys_response_status_check CHECK (response_status = ANY (ARRAY['processing'::text, 'completed'::text, 'failed'::text])),
  constraint idempotency_keys_scope_idempotency_key_key UNIQUE (scope, idempotency_key)
);

create table compliance.documents (
  id uuid default gen_random_uuid() not null,
  case_id uuid not null,
  user_id uuid not null,
  document_type text not null,
  object_path text not null,
  mime_type text not null,
  file_size_bytes bigint not null,
  status text default 'uploaded'::text not null,
  created_at timestamp with time zone default now() not null,
  reviewed_at timestamp with time zone,
  constraint documents_case_id_fkey FOREIGN KEY (case_id) REFERENCES compliance.verification_cases(id) ON DELETE RESTRICT,
  constraint documents_document_type_check CHECK (document_type = ANY (ARRAY['identity_front'::text, 'identity_back'::text, 'proof_of_address'::text, 'business_registration'::text, 'beneficial_owner'::text, 'other'::text])),
  constraint documents_file_size_bytes_check CHECK (file_size_bytes >= 1 AND file_size_bytes <= 8388608),
  constraint documents_mime_type_check CHECK (mime_type = ANY (ARRAY['application/pdf'::text, 'image/jpeg'::text, 'image/png'::text])),
  constraint documents_object_path_key UNIQUE (object_path),
  constraint documents_pkey PRIMARY KEY (id),
  constraint documents_status_check CHECK (status = ANY (ARRAY['upload_pending'::text, 'uploaded'::text, 'accepted'::text, 'rejected'::text])),
  constraint documents_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE RESTRICT
);

create table compliance.risk_alerts (
  id uuid default gen_random_uuid() not null,
  user_id uuid,
  wallet_id uuid,
  transfer_request_id uuid,
  alert_code text not null,
  severity text not null,
  status text default 'open'::text not null,
  details jsonb default '{}'::jsonb not null,
  created_at timestamp with time zone default now() not null,
  resolved_at timestamp with time zone,
  constraint risk_alerts_pkey PRIMARY KEY (id),
  constraint risk_alerts_severity_check CHECK (severity = ANY (ARRAY['low'::text, 'medium'::text, 'high'::text, 'critical'::text])),
  constraint risk_alerts_status_check CHECK (status = ANY (ARRAY['open'::text, 'investigating'::text, 'resolved'::text, 'false_positive'::text])),
  constraint risk_alerts_transfer_request_id_fkey FOREIGN KEY (transfer_request_id) REFERENCES finance.transfer_requests(id) ON DELETE RESTRICT,
  constraint risk_alerts_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE RESTRICT,
  constraint risk_alerts_wallet_id_fkey FOREIGN KEY (wallet_id) REFERENCES finance.wallets(id) ON DELETE RESTRICT
);

create table compliance.risk_events (
  id uuid default gen_random_uuid() not null,
  user_id uuid,
  payment_order_id uuid,
  event_code text not null,
  severity text not null,
  status text default 'open'::text not null,
  details jsonb default '{}'::jsonb not null,
  created_at timestamp with time zone default now() not null,
  constraint risk_events_payment_order_id_fkey FOREIGN KEY (payment_order_id) REFERENCES payments.payment_orders(id) ON DELETE RESTRICT,
  constraint risk_events_pkey PRIMARY KEY (id),
  constraint risk_events_severity_check CHECK (severity = ANY (ARRAY['low'::text, 'medium'::text, 'high'::text, 'critical'::text])),
  constraint risk_events_status_check CHECK (status = ANY (ARRAY['open'::text, 'investigating'::text, 'resolved'::text, 'dismissed'::text])),
  constraint risk_events_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE RESTRICT
);

create table compliance.verification_cases (
  id uuid default gen_random_uuid() not null,
  user_id uuid,
  business_id uuid,
  case_type text not null,
  status text default 'pending'::text not null,
  country_code character(2),
  provider_reference text,
  reviewed_at timestamp with time zone,
  created_at timestamp with time zone default now() not null,
  constraint verification_cases_business_id_fkey FOREIGN KEY (business_id) REFERENCES identity.businesses(id) ON DELETE RESTRICT,
  constraint verification_cases_case_type_check CHECK (case_type = ANY (ARRAY['kyc'::text, 'kyb'::text, 'source_of_funds'::text, 'enhanced_due_diligence'::text])),
  constraint verification_cases_check CHECK (user_id IS NOT NULL OR business_id IS NOT NULL),
  constraint verification_cases_pkey PRIMARY KEY (id),
  constraint verification_cases_status_check CHECK (status = ANY (ARRAY['pending'::text, 'in_review'::text, 'approved'::text, 'rejected'::text, 'expired'::text])),
  constraint verification_cases_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE RESTRICT
);

create table finance.beneficiaries (
  id uuid default gen_random_uuid() not null,
  owner_user_id uuid not null,
  beneficiary_name text not null,
  destination_type text not null,
  destination_token text not null,
  country_code character(2),
  currency_code character(3),
  status text default 'pending'::text not null,
  created_at timestamp with time zone default now() not null,
  constraint beneficiaries_currency_code_fkey FOREIGN KEY (currency_code) REFERENCES finance.currencies(code),
  constraint beneficiaries_destination_type_check CHECK (destination_type = ANY (ARRAY['internal_wallet'::text, 'mobile_money'::text, 'bank_account'::text])),
  constraint beneficiaries_owner_user_id_destination_type_destination_to_key UNIQUE (owner_user_id, destination_type, destination_token),
  constraint beneficiaries_owner_user_id_fkey FOREIGN KEY (owner_user_id) REFERENCES auth.users(id) ON DELETE RESTRICT,
  constraint beneficiaries_pkey PRIMARY KEY (id),
  constraint beneficiaries_status_check CHECK (status = ANY (ARRAY['pending'::text, 'verified'::text, 'blocked'::text]))
);

create table finance.currencies (
  code character(3) not null,
  name text not null,
  minor_unit smallint not null,
  active boolean default false not null,
  created_at timestamp with time zone default now() not null,
  constraint currencies_minor_unit_check CHECK (minor_unit >= 0 AND minor_unit <= 4),
  constraint currencies_pkey PRIMARY KEY (code)
);

create table finance.exchange_rates (
  id uuid default gen_random_uuid() not null,
  base_currency character(3) not null,
  quote_currency character(3) not null,
  rate numeric(24,12) not null,
  source text not null,
  observed_at timestamp with time zone not null,
  valid_until timestamp with time zone not null,
  status text default 'pending_review'::text not null,
  created_at timestamp with time zone default now() not null,
  constraint exchange_rates_base_currency_fkey FOREIGN KEY (base_currency) REFERENCES finance.currencies(code),
  constraint exchange_rates_check CHECK (base_currency <> quote_currency),
  constraint exchange_rates_pkey PRIMARY KEY (id),
  constraint exchange_rates_quote_currency_fkey FOREIGN KEY (quote_currency) REFERENCES finance.currencies(code),
  constraint exchange_rates_rate_check CHECK (rate > 0::numeric),
  constraint exchange_rates_status_check CHECK (status = ANY (ARRAY['pending_review'::text, 'approved'::text, 'expired'::text, 'rejected'::text]))
);

create table finance.journals (
  id uuid default gen_random_uuid() not null,
  reference text not null,
  journal_kind text not null,
  status text default 'draft'::text not null,
  idempotency_key text not null,
  initiated_by uuid,
  description text,
  related_journal_id uuid,
  created_at timestamp with time zone default now() not null,
  posted_at timestamp with time zone,
  constraint journals_idempotency_key_key UNIQUE (idempotency_key),
  constraint journals_initiated_by_fkey FOREIGN KEY (initiated_by) REFERENCES auth.users(id) ON DELETE RESTRICT,
  constraint journals_journal_kind_check CHECK (journal_kind = ANY (ARRAY['deposit'::text, 'withdrawal'::text, 'transfer'::text, 'payment'::text, 'refund'::text, 'fee'::text, 'adjustment'::text, 'reversal'::text, 'settlement'::text])),
  constraint journals_pkey PRIMARY KEY (id),
  constraint journals_reference_key UNIQUE (reference),
  constraint journals_related_journal_id_fkey FOREIGN KEY (related_journal_id) REFERENCES finance.journals(id) ON DELETE RESTRICT,
  constraint journals_status_check CHECK (status = ANY (ARRAY['draft'::text, 'posted'::text, 'cancelled'::text]))
);

create table finance.ledger_accounts (
  id uuid default gen_random_uuid() not null,
  wallet_id uuid,
  account_code text not null,
  account_kind text not null,
  currency_code character(3) not null,
  status text default 'active'::text not null,
  created_at timestamp with time zone default now() not null,
  constraint ledger_accounts_account_code_key UNIQUE (account_code),
  constraint ledger_accounts_account_kind_check CHECK (account_kind = ANY (ARRAY['customer_liability'::text, 'merchant_liability'::text, 'settlement_asset'::text, 'fee_revenue'::text, 'suspense'::text, 'reserve'::text])),
  constraint ledger_accounts_check CHECK ((account_kind = ANY (ARRAY['customer_liability'::text, 'merchant_liability'::text])) AND wallet_id IS NOT NULL OR (account_kind = ANY (ARRAY['settlement_asset'::text, 'fee_revenue'::text, 'suspense'::text, 'reserve'::text])) AND wallet_id IS NULL),
  constraint ledger_accounts_currency_code_fkey FOREIGN KEY (currency_code) REFERENCES finance.currencies(code),
  constraint ledger_accounts_pkey PRIMARY KEY (id),
  constraint ledger_accounts_status_check CHECK (status = ANY (ARRAY['active'::text, 'blocked'::text, 'closed'::text])),
  constraint ledger_accounts_wallet_id_fkey FOREIGN KEY (wallet_id) REFERENCES finance.wallets(id) ON DELETE RESTRICT
);

create table finance.postings (
  id uuid default gen_random_uuid() not null,
  journal_id uuid not null,
  account_id uuid not null,
  side text not null,
  amount_minor bigint not null,
  currency_code character(3) not null,
  created_at timestamp with time zone default now() not null,
  constraint postings_account_id_fkey FOREIGN KEY (account_id) REFERENCES finance.ledger_accounts(id) ON DELETE RESTRICT,
  constraint postings_amount_minor_check CHECK (amount_minor > 0),
  constraint postings_currency_code_fkey FOREIGN KEY (currency_code) REFERENCES finance.currencies(code),
  constraint postings_journal_id_fkey FOREIGN KEY (journal_id) REFERENCES finance.journals(id) ON DELETE RESTRICT,
  constraint postings_pkey PRIMARY KEY (id),
  constraint postings_side_check CHECK (side = ANY (ARRAY['debit'::text, 'credit'::text]))
);

create table finance.transaction_limits (
  id uuid default gen_random_uuid() not null,
  subject_type text not null,
  subject_id uuid not null,
  operation_type text not null,
  currency_code character(3) not null,
  per_transaction_minor bigint,
  daily_minor bigint,
  monthly_minor bigint,
  requires_manual_review boolean default true not null,
  effective_from timestamp with time zone default now() not null,
  effective_until timestamp with time zone,
  status text default 'pending_approval'::text not null,
  created_at timestamp with time zone default now() not null,
  constraint transaction_limits_check CHECK (effective_until IS NULL OR effective_until > effective_from),
  constraint transaction_limits_currency_code_fkey FOREIGN KEY (currency_code) REFERENCES finance.currencies(code),
  constraint transaction_limits_daily_minor_check CHECK (daily_minor > 0),
  constraint transaction_limits_monthly_minor_check CHECK (monthly_minor > 0),
  constraint transaction_limits_operation_type_check CHECK (operation_type = ANY (ARRAY['transfer'::text, 'cash_in'::text, 'cash_out'::text, 'payment'::text, 'fx'::text])),
  constraint transaction_limits_per_transaction_minor_check CHECK (per_transaction_minor > 0),
  constraint transaction_limits_pkey PRIMARY KEY (id),
  constraint transaction_limits_status_check CHECK (status = ANY (ARRAY['pending_approval'::text, 'active'::text, 'suspended'::text, 'expired'::text])),
  constraint transaction_limits_subject_type_check CHECK (subject_type = ANY (ARRAY['user'::text, 'business'::text, 'wallet'::text]))
);

create table finance.transfer_requests (
  id uuid default gen_random_uuid() not null,
  reference text not null,
  sender_wallet_id uuid not null,
  recipient_wallet_id uuid not null,
  amount_minor bigint not null,
  currency_code character(3) not null,
  status text default 'requested'::text not null,
  idempotency_key text not null,
  requested_by uuid not null,
  created_at timestamp with time zone default now() not null,
  updated_at timestamp with time zone default now() not null,
  constraint transfer_requests_amount_minor_check CHECK (amount_minor > 0),
  constraint transfer_requests_check CHECK (sender_wallet_id <> recipient_wallet_id),
  constraint transfer_requests_currency_code_fkey FOREIGN KEY (currency_code) REFERENCES finance.currencies(code),
  constraint transfer_requests_idempotency_key_key UNIQUE (idempotency_key),
  constraint transfer_requests_pkey PRIMARY KEY (id),
  constraint transfer_requests_recipient_wallet_id_fkey FOREIGN KEY (recipient_wallet_id) REFERENCES finance.wallets(id) ON DELETE RESTRICT,
  constraint transfer_requests_reference_key UNIQUE (reference),
  constraint transfer_requests_requested_by_fkey FOREIGN KEY (requested_by) REFERENCES auth.users(id) ON DELETE RESTRICT,
  constraint transfer_requests_sender_wallet_id_fkey FOREIGN KEY (sender_wallet_id) REFERENCES finance.wallets(id) ON DELETE RESTRICT,
  constraint transfer_requests_status_check CHECK (status = ANY (ARRAY['requested'::text, 'pending_review'::text, 'authorized'::text, 'posted'::text, 'rejected'::text, 'cancelled'::text, 'reversed'::text]))
);

create table finance.wallet_opening_requests (
  id uuid default gen_random_uuid() not null,
  wallet_id uuid not null,
  user_id uuid not null,
  currency_code character(3) not null,
  status text default 'pending'::text not null,
  created_at timestamp with time zone default now() not null,
  reviewed_at timestamp with time zone,
  constraint wallet_opening_requests_currency_code_fkey FOREIGN KEY (currency_code) REFERENCES finance.currencies(code),
  constraint wallet_opening_requests_pkey PRIMARY KEY (id),
  constraint wallet_opening_requests_status_check CHECK (status = ANY (ARRAY['pending'::text, 'approved'::text, 'rejected'::text, 'cancelled'::text])),
  constraint wallet_opening_requests_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE RESTRICT,
  constraint wallet_opening_requests_wallet_id_fkey FOREIGN KEY (wallet_id) REFERENCES finance.wallets(id) ON DELETE RESTRICT,
  constraint wallet_opening_requests_wallet_id_key UNIQUE (wallet_id)
);

create table finance.wallets (
  id uuid default gen_random_uuid() not null,
  owner_user_id uuid,
  business_id uuid,
  wallet_kind text not null,
  status text default 'pending'::text not null,
  created_at timestamp with time zone default now() not null,
  updated_at timestamp with time zone default now() not null,
  constraint wallets_business_id_fkey FOREIGN KEY (business_id) REFERENCES identity.businesses(id) ON DELETE RESTRICT,
  constraint wallets_check CHECK (wallet_kind = 'personal'::text AND owner_user_id IS NOT NULL AND business_id IS NULL OR wallet_kind = 'merchant'::text AND business_id IS NOT NULL AND owner_user_id IS NULL OR wallet_kind = 'treasury'::text AND owner_user_id IS NULL AND business_id IS NULL),
  constraint wallets_owner_user_id_fkey FOREIGN KEY (owner_user_id) REFERENCES auth.users(id) ON DELETE RESTRICT,
  constraint wallets_pkey PRIMARY KEY (id),
  constraint wallets_status_check CHECK (status = ANY (ARRAY['pending'::text, 'active'::text, 'restricted'::text, 'frozen'::text, 'closed'::text])),
  constraint wallets_wallet_kind_check CHECK (wallet_kind = ANY (ARRAY['personal'::text, 'merchant'::text, 'treasury'::text]))
);

create table identity.addiba_ids (
  user_id uuid not null,
  addiba_id text not null,
  issued_at timestamp with time zone default now() not null,
  status text default 'active'::text not null,
  constraint addiba_ids_addiba_id_key UNIQUE (addiba_id),
  constraint addiba_ids_pkey PRIMARY KEY (user_id),
  constraint addiba_ids_status_check CHECK (status = ANY (ARRAY['active'::text, 'suspended'::text, 'revoked'::text])),
  constraint addiba_ids_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE RESTRICT
);

create table identity.admin_decision_approvals (
  id uuid default gen_random_uuid() not null,
  resource_type text not null,
  resource_id uuid not null,
  decision text not null,
  requested_by uuid not null,
  confirmed_by uuid,
  status text default 'awaiting_second_approver'::text not null,
  created_at timestamp with time zone default now() not null,
  confirmed_at timestamp with time zone,
  constraint admin_decision_approvals_confirmed_by_fkey FOREIGN KEY (confirmed_by) REFERENCES auth.users(id) ON DELETE RESTRICT,
  constraint admin_decision_approvals_decision_check CHECK (decision = ANY (ARRAY['approved'::text, 'rejected'::text])),
  constraint admin_decision_approvals_pkey PRIMARY KEY (id),
  constraint admin_decision_approvals_requested_by_fkey FOREIGN KEY (requested_by) REFERENCES auth.users(id) ON DELETE RESTRICT,
  constraint admin_decision_approvals_resource_type_check CHECK (resource_type = ANY (ARRAY['verification'::text, 'wallet'::text, 'document'::text, 'connect_client'::text])),
  constraint admin_decision_approvals_status_check CHECK (status = ANY (ARRAY['awaiting_second_approver'::text, 'completed'::text, 'cancelled'::text]))
);

create table identity.admin_members (
  user_id uuid not null,
  role text not null,
  status text default 'active'::text not null,
  created_at timestamp with time zone default now() not null,
  constraint admin_members_pkey PRIMARY KEY (user_id),
  constraint admin_members_role_check CHECK (role = ANY (ARRAY['super_admin'::text, 'compliance_admin'::text, 'finance_admin'::text, 'support_readonly'::text])),
  constraint admin_members_status_check CHECK (status = ANY (ARRAY['active'::text, 'suspended'::text])),
  constraint admin_members_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE RESTRICT
);

create table identity.businesses (
  id uuid default gen_random_uuid() not null,
  owner_user_id uuid not null,
  legal_name text not null,
  country_code character(2) not null,
  registration_number text,
  verification_status text default 'pending'::text not null,
  created_at timestamp with time zone default now() not null,
  updated_at timestamp with time zone default now() not null,
  constraint businesses_owner_user_id_fkey FOREIGN KEY (owner_user_id) REFERENCES auth.users(id) ON DELETE RESTRICT,
  constraint businesses_pkey PRIMARY KEY (id),
  constraint businesses_verification_status_check CHECK (verification_status = ANY (ARRAY['pending'::text, 'in_review'::text, 'verified'::text, 'rejected'::text, 'suspended'::text]))
);

create table identity.profiles (
  user_id uuid not null,
  display_name text,
  phone_e164 text,
  country_code character(2),
  account_status text default 'pending'::text not null,
  created_at timestamp with time zone default now() not null,
  updated_at timestamp with time zone default now() not null,
  constraint profiles_account_status_check CHECK (account_status = ANY (ARRAY['pending'::text, 'active'::text, 'restricted'::text, 'closed'::text])),
  constraint profiles_phone_e164_key UNIQUE (phone_e164),
  constraint profiles_pkey PRIMARY KEY (user_id),
  constraint profiles_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE RESTRICT
);

create table payments.connect_api_events (
  id uuid default gen_random_uuid() not null,
  client_id uuid,
  event_type text not null,
  request_id text,
  response_status integer,
  created_at timestamp with time zone default now() not null,
  constraint connect_api_events_client_id_fkey FOREIGN KEY (client_id) REFERENCES payments.connect_clients(id) ON DELETE RESTRICT,
  constraint connect_api_events_pkey PRIMARY KEY (id)
);

create table payments.connect_clients (
  id uuid default gen_random_uuid() not null,
  business_id uuid not null,
  client_name text not null,
  key_hash text not null,
  scopes text[] default '{}'::text[] not null,
  status text default 'disabled'::text not null,
  created_at timestamp with time zone default now() not null,
  last_used_at timestamp with time zone,
  constraint connect_clients_business_id_fkey FOREIGN KEY (business_id) REFERENCES identity.businesses(id) ON DELETE RESTRICT,
  constraint connect_clients_key_hash_key UNIQUE (key_hash),
  constraint connect_clients_pkey PRIMARY KEY (id),
  constraint connect_clients_status_check CHECK (status = ANY (ARRAY['disabled'::text, 'pending_review'::text, 'active'::text, 'revoked'::text]))
);

create table payments.disputes (
  id uuid default gen_random_uuid() not null,
  payment_order_id uuid not null,
  opened_by uuid,
  reason_code text not null,
  description text,
  status text default 'opened'::text not null,
  resolution text,
  created_at timestamp with time zone default now() not null,
  resolved_at timestamp with time zone,
  constraint disputes_opened_by_fkey FOREIGN KEY (opened_by) REFERENCES auth.users(id) ON DELETE RESTRICT,
  constraint disputes_payment_order_id_fkey FOREIGN KEY (payment_order_id) REFERENCES payments.payment_orders(id) ON DELETE RESTRICT,
  constraint disputes_pkey PRIMARY KEY (id),
  constraint disputes_status_check CHECK (status = ANY (ARRAY['opened'::text, 'investigating'::text, 'evidence_required'::text, 'won'::text, 'lost'::text, 'closed'::text]))
);

create table payments.merchant_settlements (
  id uuid default gen_random_uuid() not null,
  business_id uuid not null,
  provider_account_id uuid,
  reference text not null,
  currency_code character(3) not null,
  gross_amount_minor bigint not null,
  fees_amount_minor bigint default 0 not null,
  net_amount_minor bigint not null,
  status text default 'pending'::text not null,
  period_start timestamp with time zone not null,
  period_end timestamp with time zone not null,
  settled_at timestamp with time zone,
  created_at timestamp with time zone default now() not null,
  constraint merchant_settlements_business_id_fkey FOREIGN KEY (business_id) REFERENCES identity.businesses(id) ON DELETE RESTRICT,
  constraint merchant_settlements_check CHECK (period_end > period_start),
  constraint merchant_settlements_check1 CHECK ((gross_amount_minor - fees_amount_minor) = net_amount_minor),
  constraint merchant_settlements_currency_code_fkey FOREIGN KEY (currency_code) REFERENCES finance.currencies(code),
  constraint merchant_settlements_fees_amount_minor_check CHECK (fees_amount_minor >= 0),
  constraint merchant_settlements_gross_amount_minor_check CHECK (gross_amount_minor >= 0),
  constraint merchant_settlements_net_amount_minor_check CHECK (net_amount_minor >= 0),
  constraint merchant_settlements_pkey PRIMARY KEY (id),
  constraint merchant_settlements_provider_account_id_fkey FOREIGN KEY (provider_account_id) REFERENCES payments.provider_accounts(id) ON DELETE RESTRICT,
  constraint merchant_settlements_reference_key UNIQUE (reference),
  constraint merchant_settlements_status_check CHECK (status = ANY (ARRAY['pending'::text, 'approved'::text, 'processing'::text, 'settled'::text, 'failed'::text, 'reversed'::text]))
);

create table payments.payment_orders (
  id uuid default gen_random_uuid() not null,
  reference text not null,
  customer_user_id uuid,
  wallet_id uuid,
  provider_account_id uuid,
  direction text not null,
  amount_minor bigint not null,
  currency_code character(3) not null,
  status text default 'created'::text not null,
  idempotency_key text not null,
  provider_reference text,
  created_at timestamp with time zone default now() not null,
  updated_at timestamp with time zone default now() not null,
  constraint payment_orders_amount_minor_check CHECK (amount_minor > 0),
  constraint payment_orders_currency_code_fkey FOREIGN KEY (currency_code) REFERENCES finance.currencies(code),
  constraint payment_orders_customer_user_id_fkey FOREIGN KEY (customer_user_id) REFERENCES auth.users(id) ON DELETE RESTRICT,
  constraint payment_orders_direction_check CHECK (direction = ANY (ARRAY['inbound'::text, 'outbound'::text])),
  constraint payment_orders_idempotency_key_key UNIQUE (idempotency_key),
  constraint payment_orders_pkey PRIMARY KEY (id),
  constraint payment_orders_provider_account_id_fkey FOREIGN KEY (provider_account_id) REFERENCES payments.provider_accounts(id) ON DELETE RESTRICT,
  constraint payment_orders_reference_key UNIQUE (reference),
  constraint payment_orders_status_check CHECK (status = ANY (ARRAY['created'::text, 'awaiting_provider'::text, 'authorized'::text, 'settled'::text, 'failed'::text, 'cancelled'::text, 'reversed'::text])),
  constraint payment_orders_wallet_id_fkey FOREIGN KEY (wallet_id) REFERENCES finance.wallets(id) ON DELETE RESTRICT
);

create table payments.provider_accounts (
  id uuid default gen_random_uuid() not null,
  provider_code text not null,
  display_name text not null,
  country_code character(2),
  currency_code character(3),
  capability text not null,
  status text default 'pending'::text not null,
  external_merchant_reference text,
  created_at timestamp with time zone default now() not null,
  constraint provider_accounts_capability_check CHECK (capability = ANY (ARRAY['mobile_money'::text, 'bank_transfer'::text, 'card'::text, 'cash_in'::text, 'cash_out'::text])),
  constraint provider_accounts_currency_code_fkey FOREIGN KEY (currency_code) REFERENCES finance.currencies(code),
  constraint provider_accounts_pkey PRIMARY KEY (id),
  constraint provider_accounts_provider_code_external_merchant_reference_key UNIQUE (provider_code, external_merchant_reference),
  constraint provider_accounts_status_check CHECK (status = ANY (ARRAY['pending_contract'::text, 'under_review'::text, 'active'::text, 'suspended'::text, 'terminated'::text]))
);

create table payments.provider_adapter_configs (
  id uuid default gen_random_uuid() not null,
  provider_code text not null,
  environment text not null,
  country_code character(2),
  currency_code character(3),
  capabilities text[] default '{}'::text[] not null,
  status text default 'disabled'::text not null,
  secret_reference text,
  created_at timestamp with time zone default now() not null,
  constraint provider_adapter_configs_environment_check CHECK (environment = ANY (ARRAY['sandbox'::text, 'production'::text])),
  constraint provider_adapter_configs_pkey PRIMARY KEY (id),
  constraint provider_adapter_configs_provider_code_environment_country__key UNIQUE (provider_code, environment, country_code, currency_code),
  constraint provider_adapter_configs_status_check CHECK (status = ANY (ARRAY['disabled'::text, 'sandbox_only'::text, 'pending_contract'::text, 'enabled'::text]))
);

create table payments.provider_events (
  id uuid default gen_random_uuid() not null,
  provider_account_id uuid not null,
  external_event_id text not null,
  event_type text not null,
  payload_hash text not null,
  received_at timestamp with time zone default now() not null,
  processed_at timestamp with time zone,
  processing_status text default 'received'::text not null,
  constraint provider_events_pkey PRIMARY KEY (id),
  constraint provider_events_processing_status_check CHECK (processing_status = ANY (ARRAY['received'::text, 'processed'::text, 'rejected'::text, 'failed'::text])),
  constraint provider_events_provider_account_id_external_event_id_key UNIQUE (provider_account_id, external_event_id),
  constraint provider_events_provider_account_id_fkey FOREIGN KEY (provider_account_id) REFERENCES payments.provider_accounts(id) ON DELETE RESTRICT
);

create table payments.reconciliation_batches (
  id uuid default gen_random_uuid() not null,
  provider_account_id uuid,
  batch_reference text not null,
  currency_code character(3) not null,
  period_start timestamp with time zone not null,
  period_end timestamp with time zone not null,
  expected_count integer default 0 not null,
  matched_count integer default 0 not null,
  exception_count integer default 0 not null,
  status text default 'received'::text not null,
  created_at timestamp with time zone default now() not null,
  closed_at timestamp with time zone,
  constraint reconciliation_batches_check CHECK (period_end > period_start),
  constraint reconciliation_batches_exception_count_check CHECK (exception_count >= 0),
  constraint reconciliation_batches_expected_count_check CHECK (expected_count >= 0),
  constraint reconciliation_batches_matched_count_check CHECK (matched_count >= 0),
  constraint reconciliation_batches_pkey PRIMARY KEY (id),
  constraint reconciliation_batches_provider_account_id_batch_reference_key UNIQUE (provider_account_id, batch_reference),
  constraint reconciliation_batches_provider_account_id_fkey FOREIGN KEY (provider_account_id) REFERENCES payments.provider_accounts(id) ON DELETE RESTRICT,
  constraint reconciliation_batches_status_check CHECK (status = ANY (ARRAY['received'::text, 'processing'::text, 'matched'::text, 'exceptions'::text, 'closed'::text]))
);

create table payments.reconciliation_items (
  id uuid default gen_random_uuid() not null,
  batch_id uuid not null,
  external_reference text not null,
  internal_reference text,
  amount_minor bigint not null,
  currency_code character(3) not null,
  status text default 'unmatched'::text not null,
  created_at timestamp with time zone default now() not null,
  constraint reconciliation_items_batch_id_external_reference_key UNIQUE (batch_id, external_reference),
  constraint reconciliation_items_batch_id_fkey FOREIGN KEY (batch_id) REFERENCES payments.reconciliation_batches(id) ON DELETE RESTRICT,
  constraint reconciliation_items_pkey PRIMARY KEY (id),
  constraint reconciliation_items_status_check CHECK (status = ANY (ARRAY['unmatched'::text, 'matched'::text, 'amount_mismatch'::text, 'missing_internal'::text, 'missing_provider'::text, 'duplicate'::text]))
);

-- NON-CONSTRAINT INDEXES
CREATE INDEX audit_events_entity_idx ON audit.events USING btree (entity_schema, entity_name, entity_id, created_at);
CREATE INDEX audit_events_actor_idx ON audit.events USING btree (actor_user_id, created_at);
CREATE INDEX documents_case_id_idx ON compliance.documents USING btree (case_id);
CREATE INDEX documents_user_id_idx ON compliance.documents USING btree (user_id);
CREATE INDEX risk_alerts_transfer_request_id_idx ON compliance.risk_alerts USING btree (transfer_request_id);
CREATE INDEX risk_alerts_user_id_idx ON compliance.risk_alerts USING btree (user_id);
CREATE INDEX risk_alerts_wallet_id_idx ON compliance.risk_alerts USING btree (wallet_id);
CREATE INDEX risk_events_status_idx ON compliance.risk_events USING btree (status, severity, created_at);
CREATE INDEX risk_events_payment_order_idx ON compliance.risk_events USING btree (payment_order_id);
CREATE INDEX risk_events_user_idx ON compliance.risk_events USING btree (user_id);
CREATE INDEX verification_cases_user_idx ON compliance.verification_cases USING btree (user_id, created_at);
CREATE INDEX verification_cases_business_idx ON compliance.verification_cases USING btree (business_id, created_at);
CREATE UNIQUE INDEX verification_one_open_kyc_per_user ON compliance.verification_cases USING btree (user_id) WHERE ((case_type = 'kyc'::text) AND (user_id IS NOT NULL) AND (status = ANY (ARRAY['pending'::text, 'in_review'::text])));
CREATE UNIQUE INDEX verification_one_open_kyb_per_business ON compliance.verification_cases USING btree (business_id) WHERE ((case_type = 'kyb'::text) AND (business_id IS NOT NULL) AND (status = ANY (ARRAY['pending'::text, 'in_review'::text])));
CREATE INDEX beneficiaries_owner_idx ON finance.beneficiaries USING btree (owner_user_id);
CREATE INDEX beneficiaries_currency_code_idx ON finance.beneficiaries USING btree (currency_code);
CREATE INDEX exchange_rates_pair_idx ON finance.exchange_rates USING btree (base_currency, quote_currency, observed_at DESC);
CREATE INDEX exchange_rates_quote_currency_idx ON finance.exchange_rates USING btree (quote_currency);
CREATE INDEX journals_status_created_idx ON finance.journals USING btree (status, created_at);
CREATE INDEX journals_initiated_by_idx ON finance.journals USING btree (initiated_by);
CREATE INDEX journals_related_journal_idx ON finance.journals USING btree (related_journal_id);
CREATE INDEX ledger_accounts_wallet_idx ON finance.ledger_accounts USING btree (wallet_id);
CREATE INDEX ledger_accounts_currency_idx ON finance.ledger_accounts USING btree (currency_code);
CREATE INDEX postings_journal_idx ON finance.postings USING btree (journal_id);
CREATE INDEX postings_account_idx ON finance.postings USING btree (account_id, created_at);
CREATE INDEX postings_currency_idx ON finance.postings USING btree (currency_code);
CREATE INDEX transaction_limits_subject_idx ON finance.transaction_limits USING btree (subject_type, subject_id, operation_type);
CREATE INDEX transaction_limits_currency_code_idx ON finance.transaction_limits USING btree (currency_code);
CREATE INDEX transfer_sender_idx ON finance.transfer_requests USING btree (sender_wallet_id, created_at);
CREATE INDEX transfer_recipient_idx ON finance.transfer_requests USING btree (recipient_wallet_id, created_at);
CREATE INDEX transfer_status_idx ON finance.transfer_requests USING btree (status, created_at);
CREATE INDEX transfer_requests_currency_code_idx ON finance.transfer_requests USING btree (currency_code);
CREATE INDEX transfer_requests_requested_by_idx ON finance.transfer_requests USING btree (requested_by);
CREATE UNIQUE INDEX wallet_opening_one_open_request_per_currency ON finance.wallet_opening_requests USING btree (user_id, currency_code) WHERE (status = ANY (ARRAY['pending'::text, 'approved'::text]));
CREATE INDEX wallet_opening_requests_currency_code_idx ON finance.wallet_opening_requests USING btree (currency_code);
CREATE INDEX wallets_owner_idx ON finance.wallets USING btree (owner_user_id);
CREATE INDEX wallets_business_idx ON finance.wallets USING btree (business_id);
CREATE UNIQUE INDEX one_pending_admin_decision_per_resource ON identity.admin_decision_approvals USING btree (resource_type, resource_id) WHERE (status = 'awaiting_second_approver'::text);
CREATE INDEX admin_decision_approvals_confirmed_by_idx ON identity.admin_decision_approvals USING btree (confirmed_by);
CREATE INDEX admin_decision_approvals_requested_by_idx ON identity.admin_decision_approvals USING btree (requested_by);
CREATE INDEX businesses_owner_idx ON identity.businesses USING btree (owner_user_id);
CREATE INDEX connect_api_events_client_id_idx ON payments.connect_api_events USING btree (client_id);
CREATE INDEX connect_api_events_rate_window_idx ON payments.connect_api_events USING btree (client_id, event_type, created_at DESC);
CREATE INDEX connect_clients_business_id_idx ON payments.connect_clients USING btree (business_id);
CREATE INDEX disputes_payment_idx ON payments.disputes USING btree (payment_order_id);
CREATE INDEX disputes_status_idx ON payments.disputes USING btree (status, created_at);
CREATE INDEX disputes_opened_by_idx ON payments.disputes USING btree (opened_by);
CREATE INDEX merchant_settlements_business_idx ON payments.merchant_settlements USING btree (business_id, created_at);
CREATE INDEX merchant_settlements_currency_code_idx ON payments.merchant_settlements USING btree (currency_code);
CREATE INDEX merchant_settlements_provider_account_id_idx ON payments.merchant_settlements USING btree (provider_account_id);
CREATE INDEX payment_orders_customer_idx ON payments.payment_orders USING btree (customer_user_id, created_at);
CREATE INDEX payment_orders_status_idx ON payments.payment_orders USING btree (status, created_at);
CREATE INDEX payment_orders_currency_idx ON payments.payment_orders USING btree (currency_code);
CREATE INDEX payment_orders_provider_idx ON payments.payment_orders USING btree (provider_account_id);
CREATE INDEX payment_orders_wallet_idx ON payments.payment_orders USING btree (wallet_id);
CREATE INDEX provider_accounts_currency_idx ON payments.provider_accounts USING btree (currency_code);

-- VIEWS
create or replace view finance.wallet_balances as  SELECT w.id AS wallet_id,
    a.currency_code,
    (COALESCE(sum(
        CASE
            WHEN ((j.id IS NOT NULL) AND (p.side = 'credit'::text)) THEN p.amount_minor
            WHEN ((j.id IS NOT NULL) AND (p.side = 'debit'::text)) THEN (- p.amount_minor)
            ELSE (0)::bigint
        END), (0)::numeric))::numeric(30,0) AS balance_minor
   FROM (((finance.wallets w
     JOIN finance.ledger_accounts a ON ((a.wallet_id = w.id)))
     LEFT JOIN finance.postings p ON ((p.account_id = a.id)))
     LEFT JOIN finance.journals j ON (((j.id = p.journal_id) AND (j.status = 'posted'::text))))
  WHERE ((w.status = 'active'::text) AND (a.account_kind = ANY (ARRAY['customer_liability'::text, 'merchant_liability'::text])))
  GROUP BY w.id, a.currency_code;

-- FUNCTIONS AND PROCEDURES
CREATE OR REPLACE FUNCTION audit.prevent_event_mutation()
 RETURNS trigger
 LANGUAGE plpgsql
 SET search_path TO 'pg_catalog'
AS $function$
begin
  raise exception 'Audit events are append-only.';
end;
$function$


CREATE OR REPLACE FUNCTION compliance.admin_document_review_queue(p_actor_user_id uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare v_result jsonb;
begin
 perform identity.assert_admin(p_actor_user_id,array['super_admin','compliance_admin']);
 select coalesce(jsonb_agg(to_jsonb(x)),'[]'::jsonb) into v_result
 from (
  select d.id,d.case_id,d.user_id,d.document_type,d.mime_type,d.file_size_bytes,d.status,d.created_at,
         v.case_type,v.country_code,p.display_name,b.legal_name
  from compliance.documents d
  join compliance.verification_cases v on v.id=d.case_id
  left join identity.profiles p on p.user_id=d.user_id
  left join identity.businesses b on b.id=v.business_id
  where d.status='uploaded'
  order by d.created_at asc limit 100
 ) x;
 return v_result;
end;
$function$


CREATE OR REPLACE FUNCTION compliance.admin_review_case(p_actor_user_id uuid, p_case_id uuid, p_decision text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare v_case compliance.verification_cases%rowtype;
begin
 perform identity.assert_admin(p_actor_user_id,array['super_admin','compliance_admin']);
 if p_decision not in ('approved','rejected') then raise exception 'Décision invalide'; end if;
 select * into v_case from compliance.verification_cases where id=p_case_id for update;
 if not found or v_case.status not in ('pending','in_review') then raise exception 'Dossier introuvable ou déjà traité'; end if;
 if v_case.user_id=p_actor_user_id or exists(
   select 1 from identity.businesses b where b.id=v_case.business_id and b.owner_user_id=p_actor_user_id
 ) then raise exception 'Un administrateur ne peut pas examiner son propre dossier'; end if;
 update compliance.verification_cases set status=p_decision,reviewed_at=now() where id=p_case_id;
 if v_case.case_type='kyb' and v_case.business_id is not null then
   update identity.businesses set verification_status=p_decision,updated_at=now() where id=v_case.business_id;
 end if;
 insert into audit.events(actor_user_id,event_type,entity_schema,entity_name,entity_id,event_data)
 values(p_actor_user_id,'compliance.case_reviewed','compliance','verification_cases',p_case_id::text,
        jsonb_build_object('decision',p_decision,'case_type',v_case.case_type));
 return jsonb_build_object('case_id',p_case_id,'status',p_decision);
end;
$function$


CREATE OR REPLACE FUNCTION compliance.admin_review_document(p_actor_user_id uuid, p_document_id uuid, p_decision text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare v_doc compliance.documents%rowtype;
begin
 perform identity.assert_admin(p_actor_user_id,array['super_admin','compliance_admin']);
 if p_decision not in ('accepted','rejected') then raise exception 'Décision invalide'; end if;
 select * into v_doc from compliance.documents where id=p_document_id for update;
 if not found or v_doc.status<>'uploaded' then raise exception 'Document introuvable ou déjà traité'; end if;
 if v_doc.user_id=p_actor_user_id then raise exception 'Un administrateur ne peut pas examiner ses propres documents'; end if;
 update compliance.documents set status=p_decision,reviewed_at=now() where id=p_document_id;
 insert into audit.events(actor_user_id,event_type,entity_schema,entity_name,entity_id,event_data)
 values(p_actor_user_id,'compliance.document_reviewed','compliance','documents',p_document_id::text,
        jsonb_build_object('decision',p_decision,'case_id',v_doc.case_id));
 return jsonb_build_object('document_id',p_document_id,'status',p_decision);
end;
$function$


CREATE OR REPLACE FUNCTION compliance.submit_admin_document_decision(p_actor_user_id uuid, p_document_id uuid, p_decision text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare v_doc compliance.documents%rowtype; v_pending identity.admin_decision_approvals%rowtype; v_normalized text;
begin
 perform identity.assert_admin(p_actor_user_id,array['super_admin','compliance_admin']);
 if p_decision not in ('accepted','rejected') then raise exception 'Décision documentaire invalide'; end if;
 v_normalized:=case when p_decision='accepted' then 'approved' else 'rejected' end;
 perform pg_advisory_xact_lock(hashtextextended('document:'||p_document_id::text,0));
 select * into v_doc from compliance.documents where id=p_document_id for update;
 if not found or v_doc.status<>'uploaded' then raise exception 'Document introuvable ou déjà traité'; end if;
 if v_doc.user_id=p_actor_user_id then raise exception 'Un administrateur ne peut pas examiner son propre document'; end if;
 select * into v_pending from identity.admin_decision_approvals
 where resource_type='document' and resource_id=p_document_id and status='awaiting_second_approver' for update;
 if not found then
   insert into identity.admin_decision_approvals(resource_type,resource_id,decision,requested_by)
   values('document',p_document_id,v_normalized,p_actor_user_id);
   insert into audit.events(actor_user_id,event_type,entity_schema,entity_name,entity_id,event_data)
   values(p_actor_user_id,'compliance.document_first_approval','compliance','documents',p_document_id::text,
          jsonb_build_object('decision',p_decision,'requires_second_approver',true));
   return jsonb_build_object('document_id',p_document_id,'status','awaiting_second_approver');
 end if;
 if v_pending.requested_by=p_actor_user_id then raise exception 'Une deuxième personne administratrice doit confirmer'; end if;
 if v_pending.decision<>v_normalized then raise exception 'La deuxième décision doit être identique à la première'; end if;
 update identity.admin_decision_approvals set confirmed_by=p_actor_user_id,status='completed',confirmed_at=now() where id=v_pending.id;
 update compliance.documents set status=p_decision,reviewed_at=now() where id=p_document_id;
 insert into audit.events(actor_user_id,event_type,entity_schema,entity_name,entity_id,event_data)
 values(p_actor_user_id,'compliance.document_double_reviewed','compliance','documents',p_document_id::text,
        jsonb_build_object('decision',p_decision,'first_approver',v_pending.requested_by,'second_approver',p_actor_user_id,'case_id',v_doc.case_id));
 return jsonb_build_object('document_id',p_document_id,'status',p_decision,'double_approved',true);
end;
$function$


CREATE OR REPLACE FUNCTION compliance.submit_admin_verification_decision(p_actor_user_id uuid, p_case_id uuid, p_decision text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare v_pending identity.admin_decision_approvals%rowtype; v_case compliance.verification_cases%rowtype;
begin
 perform identity.assert_admin(p_actor_user_id,array['super_admin','compliance_admin']);
 if p_decision not in ('approved','rejected') then raise exception 'Décision invalide'; end if;
 perform pg_advisory_xact_lock(hashtextextended('verification:'||p_case_id::text,0));
 select * into v_case from compliance.verification_cases where id=p_case_id for update;
 if not found or v_case.status not in ('pending','in_review') then raise exception 'Dossier introuvable ou déjà traité'; end if;
 if v_case.user_id=p_actor_user_id or exists(select 1 from identity.businesses b where b.id=v_case.business_id and b.owner_user_id=p_actor_user_id) then
   raise exception 'Un administrateur ne peut pas examiner son propre dossier';
 end if;
 select * into v_pending from identity.admin_decision_approvals
 where resource_type='verification' and resource_id=p_case_id and status='awaiting_second_approver' for update;
 if not found then
   insert into identity.admin_decision_approvals(resource_type,resource_id,decision,requested_by)
   values('verification',p_case_id,p_decision,p_actor_user_id);
   insert into audit.events(actor_user_id,event_type,entity_schema,entity_name,entity_id,event_data)
   values(p_actor_user_id,'compliance.decision_first_approval','compliance','verification_cases',p_case_id::text,
          jsonb_build_object('decision',p_decision,'requires_second_approver',true));
   return jsonb_build_object('case_id',p_case_id,'status','awaiting_second_approver');
 end if;
 if v_pending.requested_by=p_actor_user_id then raise exception 'Une deuxième personne administratrice doit confirmer'; end if;
 if v_pending.decision<>p_decision then raise exception 'La deuxième décision doit être identique à la première'; end if;
 update identity.admin_decision_approvals set confirmed_by=p_actor_user_id,status='completed',confirmed_at=now() where id=v_pending.id;
 update compliance.verification_cases set status=p_decision,reviewed_at=now() where id=p_case_id;
 if v_case.case_type='kyb' and v_case.business_id is not null then
   update identity.businesses set verification_status=p_decision,updated_at=now() where id=v_case.business_id;
 end if;
 update compliance.documents set status='accepted',reviewed_at=now()
 where case_id=p_case_id and p_decision='approved' and status='uploaded';
 insert into audit.events(actor_user_id,event_type,entity_schema,entity_name,entity_id,event_data)
 values(p_actor_user_id,'compliance.case_double_approved','compliance','verification_cases',p_case_id::text,
        jsonb_build_object('decision',p_decision,'first_approver',v_pending.requested_by,'second_approver',p_actor_user_id));
 return jsonb_build_object('case_id',p_case_id,'status',p_decision,'double_approved',true);
end;
$function$


CREATE OR REPLACE FUNCTION compliance.submit_business_application(p_user_id uuid, p_legal_name text, p_country_code character, p_registration_number text DEFAULT NULL::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare v_business_id uuid; v_case_id uuid;
begin
  if p_user_id is null then raise exception 'Utilisateur requis'; end if;
  if p_legal_name is null or length(trim(p_legal_name)) < 2 or length(trim(p_legal_name)) > 160 then
    raise exception 'Nom légal invalide';
  end if;
  if p_country_code is null or p_country_code !~ '^[A-Z]{2}$' then
    raise exception 'Code pays invalide';
  end if;
  if p_registration_number is not null and length(trim(p_registration_number)) > 80 then
    raise exception 'Numéro d’enregistrement trop long';
  end if;

  insert into identity.businesses(owner_user_id,legal_name,country_code,registration_number,verification_status)
  values(p_user_id,trim(p_legal_name),p_country_code,nullif(trim(p_registration_number),''),'pending')
  returning id into v_business_id;

  insert into compliance.verification_cases(user_id,business_id,case_type,status,country_code)
  values(p_user_id,v_business_id,'kyb','pending',p_country_code)
  returning id into v_case_id;

  insert into audit.events(actor_user_id,event_type,entity_schema,entity_name,entity_id,event_data)
  values(p_user_id,'compliance.kyb_requested','identity','businesses',v_business_id::text,
         jsonb_build_object('business_id',v_business_id,'case_id',v_case_id,'country_code',p_country_code));

  return jsonb_build_object('business_id',v_business_id,'case_id',v_case_id,'verification_status','pending');
end;
$function$


CREATE OR REPLACE FUNCTION compliance.submit_kyc_request(p_user_id uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare v_case_id uuid;
begin
  if p_user_id is null then raise exception 'Utilisateur requis'; end if;
  insert into compliance.verification_cases(user_id,case_type,status)
  values(p_user_id,'kyc','pending')
  returning id into v_case_id;

  insert into audit.events(actor_user_id,event_type,entity_schema,entity_name,entity_id,event_data)
  values(p_user_id,'compliance.kyc_requested','compliance','verification_cases',v_case_id::text,
         jsonb_build_object('case_type','kyc','status','pending'));

  return jsonb_build_object('case_id',v_case_id,'case_type','kyc','status','pending');
end;
$function$


CREATE OR REPLACE FUNCTION finance.admin_review_wallet(p_actor_user_id uuid, p_request_id uuid, p_decision text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare v_req finance.wallet_opening_requests%rowtype; v_wallet finance.wallets%rowtype;
begin
 perform identity.assert_admin(p_actor_user_id,array['super_admin','finance_admin']);
 if p_decision not in ('approved','rejected') then raise exception 'Décision invalide'; end if;
 select * into v_req from finance.wallet_opening_requests where id=p_request_id for update;
 if not found or v_req.status<>'pending' then raise exception 'Demande introuvable ou déjà traitée'; end if;
 select * into v_wallet from finance.wallets where id=v_req.wallet_id for update;
 if v_wallet.status<>'pending' then raise exception 'Portefeuille non éligible'; end if;
 if v_wallet.wallet_kind='personal' and not exists(
   select 1 from compliance.verification_cases c
   where c.user_id=v_req.user_id and c.case_type='kyc' and c.status='approved'
 ) then raise exception 'Vérification personnelle approuvée requise'; end if;
 if v_wallet.wallet_kind='merchant' and not exists(
   select 1 from identity.businesses b
   where b.id=v_wallet.business_id and b.verification_status='verified'
 ) then raise exception 'Vérification entreprise approuvée requise'; end if;
 if not exists(select 1 from finance.currencies c where c.code=v_req.currency_code and c.active) then
   raise exception 'Devise inactive'; end if;
 update finance.wallet_opening_requests set status=p_decision,reviewed_at=now() where id=p_request_id;
 update finance.wallets set status=case when p_decision='approved' then 'active' else 'closed' end,updated_at=now()
 where id=v_req.wallet_id;
 insert into audit.events(actor_user_id,event_type,entity_schema,entity_name,entity_id,event_data)
 values(p_actor_user_id,'wallet.request_reviewed','finance','wallet_opening_requests',p_request_id::text,
        jsonb_build_object('decision',p_decision,'wallet_id',v_req.wallet_id));
 return jsonb_build_object('request_id',p_request_id,'wallet_id',v_req.wallet_id,'status',p_decision);
end;
$function$


CREATE OR REPLACE FUNCTION finance.guard_journal_mutation()
 RETURNS trigger
 LANGUAGE plpgsql
 SET search_path TO 'pg_catalog', 'finance'
AS $function$
begin
  if old.status = 'posted' then
    raise exception 'Posted journals are immutable; use a reversal journal.';
  end if;
  if tg_op = 'DELETE' then
    if exists (select 1 from finance.postings where journal_id = old.id) then
      raise exception 'Delete draft postings before deleting a draft journal.';
    end if;
    return old;
  end if;
  return new;
end;
$function$


CREATE OR REPLACE FUNCTION finance.guard_posting()
 RETURNS trigger
 LANGUAGE plpgsql
 SET search_path TO 'pg_catalog', 'finance'
AS $function$
declare
  v_journal_status text;
  v_account_currency char(3);
begin
  if tg_op = 'UPDATE' then
    raise exception 'Ledger postings are immutable; create a correcting journal.';
  end if;

  if tg_op = 'DELETE' then
    select status into v_journal_status from finance.journals where id = old.journal_id;
    if v_journal_status <> 'draft' then
      raise exception 'Only draft journal postings may be deleted.';
    end if;
    return old;
  end if;

  select status into v_journal_status from finance.journals where id = new.journal_id;
  if v_journal_status is distinct from 'draft' then
    raise exception 'Postings can only be added to a draft journal.';
  end if;

  select currency_code into v_account_currency
  from finance.ledger_accounts where id = new.account_id and status = 'active';
  if v_account_currency is null then
    raise exception 'Ledger account is missing or inactive.';
  end if;
  if v_account_currency <> new.currency_code then
    raise exception 'Posting currency must match ledger account currency.';
  end if;
  return new;
end;
$function$


CREATE OR REPLACE FUNCTION finance.post_journal(p_journal_id uuid)
 RETURNS void
 LANGUAGE plpgsql
 SET search_path TO 'pg_catalog', 'finance'
AS $function$
declare
  v_status text;
  v_count bigint;
  v_debits numeric;
  v_credits numeric;
  v_currency_count bigint;
begin
  select status into v_status
  from finance.journals
  where id = p_journal_id
  for update;

  if v_status is distinct from 'draft' then
    raise exception 'Only a draft journal can be posted.';
  end if;

  select count(*),
         coalesce(sum(amount_minor) filter (where side = 'debit'), 0),
         coalesce(sum(amount_minor) filter (where side = 'credit'), 0),
         count(distinct currency_code)
    into v_count, v_debits, v_credits, v_currency_count
  from finance.postings
  where journal_id = p_journal_id;

  if v_count < 2 then
    raise exception 'A journal requires at least two postings.';
  end if;
  if v_currency_count <> 1 then
    raise exception 'A journal must use exactly one currency.';
  end if;
  if v_debits <> v_credits or v_debits <= 0 then
    raise exception 'Journal is not balanced.';
  end if;

  update finance.journals
  set status = 'posted', posted_at = now()
  where id = p_journal_id;
end;
$function$


CREATE OR REPLACE FUNCTION finance.request_internal_transfer(p_user_id uuid, p_sender_wallet_id uuid, p_recipient_wallet_id uuid, p_amount_minor bigint, p_currency_code character, p_idempotency_key text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
  v_sender_status text;
  v_recipient_status text;
  v_sender_account uuid;
  v_recipient_account uuid;
  v_available numeric(30,0);
  v_existing finance.transfer_requests%rowtype;
  v_transfer finance.transfer_requests%rowtype;
  v_reference text;
begin
  if p_user_id is null or p_sender_wallet_id is null or p_recipient_wallet_id is null
     or p_sender_wallet_id = p_recipient_wallet_id
     or p_amount_minor is null or p_amount_minor <= 0
     or p_currency_code is null
     or p_idempotency_key is null
     or length(p_idempotency_key) < 16 or length(p_idempotency_key) > 128 then
    raise exception 'Paramètres de transfert invalides';
  end if;

  -- Sérialise les requêtes qui réutilisent la même clé, même en concurrence.
  perform pg_advisory_xact_lock(hashtextextended('transfer-idem:' || p_idempotency_key, 0));

  -- Une répétition doit renvoyer exactement la demande d'origine, sans refaire
  -- les contrôles de solde, et une clé ne peut pas représenter deux opérations.
  select * into v_existing
  from finance.transfer_requests
  where idempotency_key = p_idempotency_key;

  if found then
    if v_existing.requested_by <> p_user_id then
      raise exception 'Clé de requête déjà utilisée';
    end if;
    if v_existing.sender_wallet_id <> p_sender_wallet_id
       or v_existing.recipient_wallet_id <> p_recipient_wallet_id
       or v_existing.amount_minor <> p_amount_minor
       or v_existing.currency_code <> p_currency_code then
      raise exception 'Clé d’idempotence réutilisée avec des paramètres différents';
    end if;
    return jsonb_build_object(
      'id',v_existing.id,'reference',v_existing.reference,
      'status',v_existing.status,'amount_minor',v_existing.amount_minor,
      'currency_code',v_existing.currency_code,'repeated_request',true
    );
  end if;

  select status into v_sender_status
  from finance.wallets
  where id = p_sender_wallet_id and owner_user_id = p_user_id
  for update;

  if not found or v_sender_status <> 'active' then
    raise exception 'Portefeuille expéditeur indisponible';
  end if;

  select status into v_recipient_status
  from finance.wallets
  where id = p_recipient_wallet_id;

  if not found or v_recipient_status <> 'active' then
    raise exception 'Portefeuille destinataire indisponible';
  end if;

  if not exists (
    select 1 from finance.currencies c
    where c.code = p_currency_code and c.active = true
  ) then
    raise exception 'Cette devise ou les transferts ne sont pas activés';
  end if;

  select id into v_sender_account
  from finance.ledger_accounts
  where wallet_id = p_sender_wallet_id
    and currency_code = p_currency_code
    and account_kind = 'customer_liability'
    and status = 'active';

  select id into v_recipient_account
  from finance.ledger_accounts
  where wallet_id = p_recipient_wallet_id
    and currency_code = p_currency_code
    and account_kind = 'customer_liability'
    and status = 'active';

  if v_sender_account is null or v_recipient_account is null then
    raise exception 'Comptes comptables indisponibles pour cette devise';
  end if;

  select coalesce(sum(
    case when p.side = 'credit' then p.amount_minor else -p.amount_minor end
  ),0)
  into v_available
  from finance.postings p
  join finance.journals j on j.id = p.journal_id
  where p.account_id = v_sender_account
    and p.currency_code = p_currency_code
    and j.status = 'posted';

  if v_available < p_amount_minor then
    raise exception 'Solde disponible insuffisant';
  end if;

  v_reference := 'TRF-' || upper(substr(replace(gen_random_uuid()::text,'-',''),1,16));

  insert into finance.transfer_requests(
    reference,sender_wallet_id,recipient_wallet_id,amount_minor,
    currency_code,status,idempotency_key,requested_by
  ) values (
    v_reference,p_sender_wallet_id,p_recipient_wallet_id,p_amount_minor,
    p_currency_code,'requested',p_idempotency_key,p_user_id
  )
  returning * into v_transfer;

  insert into audit.events(
    actor_user_id,event_type,entity_schema,entity_name,entity_id,request_id,event_data
  ) values (
    p_user_id,'transfer.requested','finance','transfer_requests',
    v_transfer.id::text,p_idempotency_key,
    jsonb_build_object(
      'reference',v_reference,'amount_minor',p_amount_minor,
      'currency_code',p_currency_code,'status','requested'
    )
  );

  return jsonb_build_object(
    'id',v_transfer.id,'reference',v_transfer.reference,
    'status',v_transfer.status,'amount_minor',v_transfer.amount_minor,
    'currency_code',v_transfer.currency_code,'repeated_request',false
  );
end;
$function$


CREATE OR REPLACE FUNCTION finance.request_merchant_wallet(p_user_id uuid, p_business_id uuid, p_currency_code character)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare v_wallet_id uuid; v_request_id uuid; v_account_id uuid; v_code text;
begin
 if p_user_id is null or p_business_id is null then raise exception 'Informations requises'; end if;
 if not exists(select 1 from identity.businesses b where b.id=p_business_id and b.owner_user_id=p_user_id and b.verification_status='verified') then
   raise exception 'Entreprise vérifiée requise';
 end if;
 if not exists(select 1 from finance.currencies c where c.code=p_currency_code and c.active) then
   raise exception 'Devise inactive ou non référencée';
 end if;
 if exists(select 1 from finance.wallets w where w.business_id=p_business_id and w.wallet_kind='merchant' and w.status in ('pending','active')) then
   raise exception 'Un portefeuille marchand existe déjà';
 end if;
 insert into finance.wallets(business_id,wallet_kind,status) values(p_business_id,'merchant','pending') returning id into v_wallet_id;
 v_code:='MER-'||upper(replace(gen_random_uuid()::text,'-',''));
 insert into finance.ledger_accounts(wallet_id,account_code,account_kind,currency_code,status)
 values(v_wallet_id,v_code,'customer_liability',p_currency_code,'active') returning id into v_account_id;
 insert into finance.wallet_opening_requests(wallet_id,user_id,currency_code,status)
 values(v_wallet_id,p_user_id,p_currency_code,'pending') returning id into v_request_id;
 insert into audit.events(actor_user_id,event_type,entity_schema,entity_name,entity_id,event_data)
 values(p_user_id,'merchant.wallet_requested','finance','wallet_opening_requests',v_request_id::text,
 jsonb_build_object('business_id',p_business_id,'wallet_id',v_wallet_id,'currency_code',p_currency_code));
 return jsonb_build_object('request_id',v_request_id,'wallet_id',v_wallet_id,'status','pending');
end;
$function$


CREATE OR REPLACE FUNCTION finance.request_personal_wallet(p_user_id uuid, p_currency_code character)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
  v_wallet_id uuid;
  v_request_id uuid;
  v_account_id uuid;
  v_account_code text;
begin
  if p_user_id is null then
    raise exception 'User requis';
  end if;

  if not exists (
    select 1 from finance.currencies c where c.code = p_currency_code
  ) then
    raise exception 'Devise non référencée';
  end if;

  if exists (
    select 1 from finance.wallet_opening_requests r
    where r.user_id = p_user_id
      and r.currency_code = p_currency_code
      and r.status in ('pending','approved')
  ) then
    raise exception 'Une demande ou un portefeuille existe déjà pour cette devise';
  end if;

  insert into finance.wallets(owner_user_id,wallet_kind,status)
  values (p_user_id,'personal','pending')
  returning id into v_wallet_id;

  v_account_code := 'CUS-' || upper(replace(gen_random_uuid()::text,'-',''));

  insert into finance.ledger_accounts(
    wallet_id,account_code,account_kind,currency_code,status
  ) values (
    v_wallet_id,v_account_code,'customer_liability',p_currency_code,'active'
  ) returning id into v_account_id;

  insert into finance.wallet_opening_requests(
    wallet_id,user_id,currency_code,status
  ) values (
    v_wallet_id,p_user_id,p_currency_code,'pending'
  ) returning id into v_request_id;

  insert into audit.events(
    actor_user_id,event_type,entity_schema,entity_name,entity_id,event_data
  ) values (
    p_user_id,'wallet.open_requested','finance','wallet_opening_requests',
    v_request_id::text,
    jsonb_build_object('wallet_id',v_wallet_id,'currency_code',p_currency_code,'status','pending')
  );

  return jsonb_build_object(
    'request_id',v_request_id,
    'wallet_id',v_wallet_id,
    'ledger_account_id',v_account_id,
    'currency_code',p_currency_code,
    'status','pending'
  );
end;
$function$


CREATE OR REPLACE FUNCTION finance.submit_admin_wallet_decision(p_actor_user_id uuid, p_request_id uuid, p_decision text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare v_pending identity.admin_decision_approvals%rowtype; v_req finance.wallet_opening_requests%rowtype; v_wallet finance.wallets%rowtype;
begin
 perform identity.assert_admin(p_actor_user_id,array['super_admin','finance_admin']);
 if p_decision not in ('approved','rejected') then raise exception 'Décision invalide'; end if;
 perform pg_advisory_xact_lock(hashtextextended('wallet:'||p_request_id::text,0));
 select * into v_req from finance.wallet_opening_requests where id=p_request_id for update;
 if not found or v_req.status<>'pending' then raise exception 'Demande introuvable ou déjà traitée'; end if;
 select * into v_wallet from finance.wallets where id=v_req.wallet_id for update;
 if v_wallet.status<>'pending' then raise exception 'Portefeuille non éligible'; end if;
 if p_decision='approved' then
   if v_wallet.wallet_kind='personal' and not exists(select 1 from compliance.verification_cases c where c.user_id=v_req.user_id and c.case_type='kyc' and c.status='approved') then
     raise exception 'Vérification personnelle approuvée requise';
   end if;
   if v_wallet.wallet_kind='merchant' and not exists(select 1 from identity.businesses b where b.id=v_wallet.business_id and b.verification_status='verified') then
     raise exception 'Vérification entreprise approuvée requise';
   end if;
   if not exists(select 1 from finance.currencies c where c.code=v_req.currency_code and c.active) then raise exception 'Devise inactive'; end if;
 end if;
 select * into v_pending from identity.admin_decision_approvals
 where resource_type='wallet' and resource_id=p_request_id and status='awaiting_second_approver' for update;
 if not found then
   insert into identity.admin_decision_approvals(resource_type,resource_id,decision,requested_by)
   values('wallet',p_request_id,p_decision,p_actor_user_id);
   insert into audit.events(actor_user_id,event_type,entity_schema,entity_name,entity_id,event_data)
   values(p_actor_user_id,'wallet.decision_first_approval','finance','wallet_opening_requests',p_request_id::text,
          jsonb_build_object('decision',p_decision,'requires_second_approver',true));
   return jsonb_build_object('request_id',p_request_id,'status','awaiting_second_approver');
 end if;
 if v_pending.requested_by=p_actor_user_id then raise exception 'Une deuxième personne administratrice doit confirmer'; end if;
 if v_pending.decision<>p_decision then raise exception 'La deuxième décision doit être identique à la première'; end if;
 update identity.admin_decision_approvals set confirmed_by=p_actor_user_id,status='completed',confirmed_at=now() where id=v_pending.id;
 update finance.wallet_opening_requests set status=p_decision,reviewed_at=now() where id=p_request_id;
 update finance.wallets set status=case when p_decision='approved' then 'active' else 'closed' end,updated_at=now() where id=v_req.wallet_id;
 insert into audit.events(actor_user_id,event_type,entity_schema,entity_name,entity_id,event_data)
 values(p_actor_user_id,'wallet.request_double_reviewed','finance','wallet_opening_requests',p_request_id::text,
        jsonb_build_object('decision',p_decision,'wallet_id',v_req.wallet_id,'first_approver',v_pending.requested_by,'second_approver',p_actor_user_id));
 return jsonb_build_object('request_id',p_request_id,'wallet_id',v_req.wallet_id,'status',p_decision,'double_approved',true);
end;
$function$


CREATE OR REPLACE FUNCTION identity.admin_review_queue(p_actor_user_id uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare v_result jsonb;
begin
 perform identity.assert_admin(p_actor_user_id,array['super_admin','compliance_admin','finance_admin','support_readonly']);
 select jsonb_build_object(
  'verification_cases',coalesce((select jsonb_agg(to_jsonb(x)) from (
    select v.id,v.case_type,v.status,v.user_id,v.business_id,v.country_code,v.created_at,b.legal_name,p.display_name,
      exists(select 1 from identity.admin_decision_approvals a where a.resource_type='verification' and a.resource_id=v.id and a.status='awaiting_second_approver') as awaiting_second_approval
    from compliance.verification_cases v left join identity.businesses b on b.id=v.business_id left join identity.profiles p on p.user_id=v.user_id
    where v.status in ('pending','in_review') order by v.created_at asc limit 100
  ) x),'[]'::jsonb),
  'wallet_requests',coalesce((select jsonb_agg(to_jsonb(x)) from (
    select r.id,r.wallet_id,r.user_id,r.currency_code,r.status,r.created_at,w.wallet_kind,w.business_id,b.legal_name,p.display_name,
      exists(select 1 from identity.admin_decision_approvals a where a.resource_type='wallet' and a.resource_id=r.id and a.status='awaiting_second_approver') as awaiting_second_approval
    from finance.wallet_opening_requests r join finance.wallets w on w.id=r.wallet_id left join identity.businesses b on b.id=w.business_id left join identity.profiles p on p.user_id=r.user_id
    where r.status='pending' order by r.created_at asc limit 100
  ) x),'[]'::jsonb)
 ) into v_result;
 return v_result;
end;
$function$


CREATE OR REPLACE FUNCTION identity.assert_admin(p_actor_user_id uuid, p_allowed_roles text[])
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
begin
 if p_actor_user_id is null or not exists (
   select 1 from identity.admin_members m
   where m.user_id=p_actor_user_id and m.status='active' and m.role=any(p_allowed_roles)
 ) then raise exception 'Accès administrateur refusé'; end if;
end;
$function$


CREATE OR REPLACE FUNCTION identity.handle_new_auth_user()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
  v_addiba_id text;
begin
  v_addiba_id := 'ADB-' || upper(substr(replace(gen_random_uuid()::text, '-', ''), 1, 12));

  insert into identity.profiles(user_id, display_name, account_status)
  values (
    new.id,
    nullif(trim(coalesce(new.raw_user_meta_data ->> 'display_name', '')), ''),
    'pending'
  )
  on conflict (user_id) do nothing;

  insert into identity.addiba_ids(user_id, addiba_id, status)
  values (new.id, v_addiba_id, 'active')
  on conflict (user_id) do nothing;

  return new;
end;
$function$


CREATE OR REPLACE FUNCTION payments.register_connect_api_request(p_client_id uuid)
 RETURNS uuid
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare v_count integer; v_id uuid; v_status text;
begin
 perform pg_advisory_xact_lock(hashtextextended('connect-rate:'||p_client_id::text,0));
 select status into v_status from payments.connect_clients where id=p_client_id for update;
 if not found or v_status <> 'active' then raise exception 'Clé API inactive ou révoquée'; end if;
 select count(*) into v_count from payments.connect_api_events
 where client_id=p_client_id and event_type='api.request'
 and created_at >= now()-interval '60 seconds';
 if v_count >= 60 then raise exception 'Limite de 60 requêtes par minute atteinte'; end if;
 insert into payments.connect_api_events(client_id,event_type,request_id,response_status)
 values(p_client_id,'api.request',gen_random_uuid()::text,0) returning id into v_id;
 return v_id;
end;
$function$


CREATE OR REPLACE FUNCTION payments.submit_admin_connect_client_decision(p_actor_user_id uuid, p_client_id uuid, p_decision text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare v_pending identity.admin_decision_approvals%rowtype; v_client payments.connect_clients%rowtype; v_owner uuid;
begin
 perform identity.assert_admin(p_actor_user_id,array['super_admin','compliance_admin']);
 if p_decision not in ('approved','rejected') then raise exception 'Décision invalide'; end if;
 perform pg_advisory_xact_lock(hashtextextended('connect-client:'||p_client_id::text,0));
 select * into v_client from payments.connect_clients where id=p_client_id for update;
 if not found or v_client.status <> 'pending_review' then raise exception 'Clé API introuvable ou déjà traitée'; end if;
 select owner_user_id into v_owner from identity.businesses where id=v_client.business_id;
 if v_owner=p_actor_user_id then raise exception 'Un administrateur ne peut pas approuver sa propre entreprise'; end if;
 select * into v_pending from identity.admin_decision_approvals where resource_type='connect_client' and resource_id=p_client_id and status='awaiting_second_approver' for update;
 if not found then
   insert into identity.admin_decision_approvals(resource_type,resource_id,decision,requested_by) values('connect_client',p_client_id,p_decision,p_actor_user_id);
   insert into audit.events(actor_user_id,event_type,entity_schema,entity_name,entity_id,event_data) values(p_actor_user_id,'connect.key_first_approval','payments','connect_clients',p_client_id::text,jsonb_build_object('decision',p_decision,'requires_second_approver',true));
   return jsonb_build_object('client_id',p_client_id,'status','awaiting_second_approver');
 end if;
 if v_pending.requested_by=p_actor_user_id then raise exception 'Un deuxième administrateur doit confirmer'; end if;
 if v_pending.decision<>p_decision then raise exception 'La deuxième décision doit être identique à la première'; end if;
 update identity.admin_decision_approvals set confirmed_by=p_actor_user_id,status='completed',confirmed_at=now() where id=v_pending.id;
 update payments.connect_clients set status=case when p_decision='approved' then 'active' else 'disabled' end where id=p_client_id and status='pending_review';
 insert into audit.events(actor_user_id,event_type,entity_schema,entity_name,entity_id,event_data) values(p_actor_user_id,'connect.key_double_reviewed','payments','connect_clients',p_client_id::text,jsonb_build_object('decision',p_decision,'first_approver',v_pending.requested_by,'second_approver',p_actor_user_id));
 return jsonb_build_object('client_id',p_client_id,'status',case when p_decision='approved' then 'active' else 'disabled' end,'double_approved',true);
end;
$function$


-- TRIGGERS
CREATE TRIGGER audit_events_immutable BEFORE DELETE OR UPDATE ON audit.events FOR EACH ROW EXECUTE FUNCTION audit.prevent_event_mutation();
CREATE TRIGGER journals_immutable_after_posting BEFORE DELETE OR UPDATE ON finance.journals FOR EACH ROW EXECUTE FUNCTION finance.guard_journal_mutation();
CREATE TRIGGER postings_guard BEFORE INSERT OR DELETE OR UPDATE ON finance.postings FOR EACH ROW EXECUTE FUNCTION finance.guard_posting();

-- ROW LEVEL SECURITY
alter table audit.events enable row level security;
alter table audit.idempotency_keys enable row level security;
alter table compliance.documents enable row level security;
alter table compliance.risk_alerts enable row level security;
alter table compliance.risk_events enable row level security;
alter table compliance.verification_cases enable row level security;
alter table finance.beneficiaries enable row level security;
alter table finance.currencies enable row level security;
alter table finance.exchange_rates enable row level security;
alter table finance.journals enable row level security;
alter table finance.ledger_accounts enable row level security;
alter table finance.postings enable row level security;
alter table finance.transaction_limits enable row level security;
alter table finance.transfer_requests enable row level security;
alter table finance.wallet_opening_requests enable row level security;
alter table finance.wallets enable row level security;
alter table identity.addiba_ids enable row level security;
alter table identity.admin_decision_approvals enable row level security;
alter table identity.admin_members enable row level security;
alter table identity.businesses enable row level security;
alter table identity.profiles enable row level security;
alter table payments.connect_api_events enable row level security;
alter table payments.connect_clients enable row level security;
alter table payments.disputes enable row level security;
alter table payments.merchant_settlements enable row level security;
alter table payments.payment_orders enable row level security;
alter table payments.provider_accounts enable row level security;
alter table payments.provider_adapter_configs enable row level security;
alter table payments.provider_events enable row level security;
alter table payments.reconciliation_batches enable row level security;
alter table payments.reconciliation_items enable row level security;

-- RLS POLICIES
create policy deny_direct_client_access on audit.events as restrictive for all to anon, authenticated using (false) with check (false);
create policy deny_direct_client_access on audit.idempotency_keys as restrictive for all to anon, authenticated using (false) with check (false);
create policy deny_direct_client_access on compliance.risk_events as restrictive for all to anon, authenticated using (false) with check (false);
create policy deny_direct_client_access on compliance.verification_cases as restrictive for all to anon, authenticated using (false) with check (false);
create policy "Users can create their own beneficiaries" on finance.beneficiaries as permissive for insert to authenticated with check ((( SELECT auth.uid() AS uid) = owner_user_id));
create policy "Users can delete their own beneficiaries" on finance.beneficiaries as permissive for delete to authenticated using ((( SELECT auth.uid() AS uid) = owner_user_id));
create policy "Users can read their own beneficiaries" on finance.beneficiaries as permissive for select to authenticated using ((( SELECT auth.uid() AS uid) = owner_user_id));
create policy currencies_read_catalog on finance.currencies as permissive for select to authenticated using (true);
create policy deny_direct_client_access on finance.currencies as restrictive for all to anon, authenticated using (false) with check (false);
create policy deny_direct_client_access on finance.exchange_rates as restrictive for all to anon, authenticated using (false) with check (false);
create policy journals_read_own on finance.journals as permissive for select to authenticated using ((initiated_by = ( SELECT auth.uid() AS uid)));
create policy ledger_accounts_read_own on finance.ledger_accounts as permissive for select to authenticated using ((EXISTS ( SELECT 1
   FROM finance.wallets w
  WHERE ((w.id = ledger_accounts.wallet_id) AND ((w.owner_user_id = ( SELECT auth.uid() AS uid)) OR (EXISTS ( SELECT 1
           FROM identity.businesses b
          WHERE ((b.id = w.business_id) AND (b.owner_user_id = ( SELECT auth.uid() AS uid))))))))));
create policy postings_read_own on finance.postings as permissive for select to authenticated using (((EXISTS ( SELECT 1
   FROM (finance.ledger_accounts a
     JOIN finance.wallets w ON ((w.id = a.wallet_id)))
  WHERE ((a.id = postings.account_id) AND ((w.owner_user_id = ( SELECT auth.uid() AS uid)) OR (EXISTS ( SELECT 1
           FROM identity.businesses b
          WHERE ((b.id = w.business_id) AND (b.owner_user_id = ( SELECT auth.uid() AS uid))))))))) AND (EXISTS ( SELECT 1
   FROM finance.journals j
  WHERE ((j.id = postings.journal_id) AND (j.status = 'posted'::text))))));
create policy deny_direct_client_access on finance.transaction_limits as restrictive for all to anon, authenticated using (false) with check (false);
create policy transfer_requests_create_own on finance.transfer_requests as permissive for insert to authenticated with check (((requested_by = ( SELECT auth.uid() AS uid)) AND (status = 'requested'::text) AND (EXISTS ( SELECT 1
   FROM finance.wallets sender
  WHERE ((sender.id = transfer_requests.sender_wallet_id) AND (sender.status = 'active'::text) AND ((sender.owner_user_id = ( SELECT auth.uid() AS uid)) OR (EXISTS ( SELECT 1
           FROM identity.businesses b
          WHERE ((b.id = sender.business_id) AND (b.owner_user_id = ( SELECT auth.uid() AS uid)) AND (b.verification_status = 'verified'::text)))))))) AND (EXISTS ( SELECT 1
   FROM finance.wallets recipient
  WHERE ((recipient.id = transfer_requests.recipient_wallet_id) AND (recipient.status = 'active'::text)))) AND (EXISTS ( SELECT 1
   FROM finance.ledger_accounts sender_account
  WHERE ((sender_account.wallet_id = transfer_requests.sender_wallet_id) AND (sender_account.currency_code = transfer_requests.currency_code)))) AND (EXISTS ( SELECT 1
   FROM finance.ledger_accounts recipient_account
  WHERE ((recipient_account.wallet_id = transfer_requests.recipient_wallet_id) AND (recipient_account.currency_code = transfer_requests.currency_code))))));
create policy transfer_requests_read_participant on finance.transfer_requests as permissive for select to authenticated using (((requested_by = ( SELECT auth.uid() AS uid)) OR (EXISTS ( SELECT 1
   FROM finance.wallets w
  WHERE ((w.id = transfer_requests.recipient_wallet_id) AND (w.owner_user_id = ( SELECT auth.uid() AS uid))))) OR (EXISTS ( SELECT 1
   FROM (finance.wallets w
     JOIN identity.businesses b ON ((b.id = w.business_id)))
  WHERE ((w.id = transfer_requests.recipient_wallet_id) AND (b.owner_user_id = ( SELECT auth.uid() AS uid)))))));
create policy wallet_opening_requests_read_own on finance.wallet_opening_requests as permissive for select to authenticated using ((user_id = ( SELECT auth.uid() AS uid)));
create policy wallets_read_own on finance.wallets as permissive for select to authenticated using (((owner_user_id = ( SELECT auth.uid() AS uid)) OR (EXISTS ( SELECT 1
   FROM identity.businesses b
  WHERE ((b.id = wallets.business_id) AND (b.owner_user_id = ( SELECT auth.uid() AS uid)))))));
create policy "Users can read their own ADDIBA ID" on identity.addiba_ids as permissive for select to authenticated using ((( SELECT auth.uid() AS uid) = user_id));
create policy "Business owners can create their businesses" on identity.businesses as permissive for insert to authenticated with check ((( SELECT auth.uid() AS uid) = owner_user_id));
create policy "Business owners can read their businesses" on identity.businesses as permissive for select to authenticated using ((( SELECT auth.uid() AS uid) = owner_user_id));
create policy "Business owners can update their business details" on identity.businesses as permissive for update to authenticated using ((( SELECT auth.uid() AS uid) = owner_user_id)) with check ((( SELECT auth.uid() AS uid) = owner_user_id));
create policy "Users can read their own profile" on identity.profiles as permissive for select to authenticated using ((( SELECT auth.uid() AS uid) = user_id));
create policy "Users can update their own basic profile" on identity.profiles as permissive for update to authenticated using ((( SELECT auth.uid() AS uid) = user_id)) with check ((( SELECT auth.uid() AS uid) = user_id));
create policy deny_direct_client_access on payments.disputes as restrictive for all to anon, authenticated using (false) with check (false);
create policy deny_direct_client_access on payments.merchant_settlements as restrictive for all to anon, authenticated using (false) with check (false);
create policy deny_direct_client_access on payments.payment_orders as restrictive for all to anon, authenticated using (false) with check (false);
create policy deny_direct_client_access on payments.provider_accounts as restrictive for all to anon, authenticated using (false) with check (false);
create policy deny_direct_client_access on payments.provider_events as restrictive for all to anon, authenticated using (false) with check (false);

-- TABLE GRANTS
grant DELETE on table audit.events to service_role;
grant INSERT on table audit.events to service_role;
grant REFERENCES on table audit.events to service_role;
grant SELECT on table audit.events to service_role;
grant TRIGGER on table audit.events to service_role;
grant TRUNCATE on table audit.events to service_role;
grant UPDATE on table audit.events to service_role;
grant DELETE on table audit.idempotency_keys to service_role;
grant INSERT on table audit.idempotency_keys to service_role;
grant REFERENCES on table audit.idempotency_keys to service_role;
grant SELECT on table audit.idempotency_keys to service_role;
grant TRIGGER on table audit.idempotency_keys to service_role;
grant TRUNCATE on table audit.idempotency_keys to service_role;
grant UPDATE on table audit.idempotency_keys to service_role;
grant DELETE on table compliance.documents to service_role;
grant INSERT on table compliance.documents to service_role;
grant REFERENCES on table compliance.documents to service_role;
grant SELECT on table compliance.documents to service_role;
grant TRIGGER on table compliance.documents to service_role;
grant TRUNCATE on table compliance.documents to service_role;
grant UPDATE on table compliance.documents to service_role;
grant DELETE on table compliance.risk_alerts to service_role;
grant INSERT on table compliance.risk_alerts to service_role;
grant REFERENCES on table compliance.risk_alerts to service_role;
grant SELECT on table compliance.risk_alerts to service_role;
grant TRIGGER on table compliance.risk_alerts to service_role;
grant TRUNCATE on table compliance.risk_alerts to service_role;
grant UPDATE on table compliance.risk_alerts to service_role;
grant DELETE on table compliance.risk_events to service_role;
grant INSERT on table compliance.risk_events to service_role;
grant REFERENCES on table compliance.risk_events to service_role;
grant SELECT on table compliance.risk_events to service_role;
grant TRIGGER on table compliance.risk_events to service_role;
grant TRUNCATE on table compliance.risk_events to service_role;
grant UPDATE on table compliance.risk_events to service_role;
grant DELETE on table compliance.verification_cases to service_role;
grant INSERT on table compliance.verification_cases to service_role;
grant REFERENCES on table compliance.verification_cases to service_role;
grant SELECT on table compliance.verification_cases to service_role;
grant TRIGGER on table compliance.verification_cases to service_role;
grant TRUNCATE on table compliance.verification_cases to service_role;
grant UPDATE on table compliance.verification_cases to service_role;
grant DELETE on table finance.beneficiaries to authenticated;
grant INSERT on table finance.beneficiaries to authenticated;
grant SELECT on table finance.beneficiaries to authenticated;
grant DELETE on table finance.beneficiaries to service_role;
grant INSERT on table finance.beneficiaries to service_role;
grant REFERENCES on table finance.beneficiaries to service_role;
grant SELECT on table finance.beneficiaries to service_role;
grant TRIGGER on table finance.beneficiaries to service_role;
grant TRUNCATE on table finance.beneficiaries to service_role;
grant UPDATE on table finance.beneficiaries to service_role;
grant SELECT on table finance.currencies to authenticated;
grant DELETE on table finance.currencies to service_role;
grant INSERT on table finance.currencies to service_role;
grant REFERENCES on table finance.currencies to service_role;
grant SELECT on table finance.currencies to service_role;
grant TRIGGER on table finance.currencies to service_role;
grant TRUNCATE on table finance.currencies to service_role;
grant UPDATE on table finance.currencies to service_role;
grant DELETE on table finance.exchange_rates to service_role;
grant INSERT on table finance.exchange_rates to service_role;
grant REFERENCES on table finance.exchange_rates to service_role;
grant SELECT on table finance.exchange_rates to service_role;
grant TRIGGER on table finance.exchange_rates to service_role;
grant TRUNCATE on table finance.exchange_rates to service_role;
grant UPDATE on table finance.exchange_rates to service_role;
grant SELECT on table finance.journals to authenticated;
grant DELETE on table finance.journals to service_role;
grant INSERT on table finance.journals to service_role;
grant REFERENCES on table finance.journals to service_role;
grant SELECT on table finance.journals to service_role;
grant TRIGGER on table finance.journals to service_role;
grant TRUNCATE on table finance.journals to service_role;
grant UPDATE on table finance.journals to service_role;
grant SELECT on table finance.ledger_accounts to authenticated;
grant DELETE on table finance.ledger_accounts to service_role;
grant INSERT on table finance.ledger_accounts to service_role;
grant REFERENCES on table finance.ledger_accounts to service_role;
grant SELECT on table finance.ledger_accounts to service_role;
grant TRIGGER on table finance.ledger_accounts to service_role;
grant TRUNCATE on table finance.ledger_accounts to service_role;
grant UPDATE on table finance.ledger_accounts to service_role;
grant SELECT on table finance.postings to authenticated;
grant DELETE on table finance.postings to service_role;
grant INSERT on table finance.postings to service_role;
grant REFERENCES on table finance.postings to service_role;
grant SELECT on table finance.postings to service_role;
grant TRIGGER on table finance.postings to service_role;
grant TRUNCATE on table finance.postings to service_role;
grant UPDATE on table finance.postings to service_role;
grant DELETE on table finance.transaction_limits to service_role;
grant INSERT on table finance.transaction_limits to service_role;
grant REFERENCES on table finance.transaction_limits to service_role;
grant SELECT on table finance.transaction_limits to service_role;
grant TRIGGER on table finance.transaction_limits to service_role;
grant TRUNCATE on table finance.transaction_limits to service_role;
grant UPDATE on table finance.transaction_limits to service_role;
grant INSERT on table finance.transfer_requests to authenticated;
grant SELECT on table finance.transfer_requests to authenticated;
grant DELETE on table finance.transfer_requests to service_role;
grant INSERT on table finance.transfer_requests to service_role;
grant REFERENCES on table finance.transfer_requests to service_role;
grant SELECT on table finance.transfer_requests to service_role;
grant TRIGGER on table finance.transfer_requests to service_role;
grant TRUNCATE on table finance.transfer_requests to service_role;
grant UPDATE on table finance.transfer_requests to service_role;
grant SELECT on table finance.wallet_balances to authenticated;
grant DELETE on table finance.wallet_balances to service_role;
grant INSERT on table finance.wallet_balances to service_role;
grant REFERENCES on table finance.wallet_balances to service_role;
grant SELECT on table finance.wallet_balances to service_role;
grant TRIGGER on table finance.wallet_balances to service_role;
grant TRUNCATE on table finance.wallet_balances to service_role;
grant UPDATE on table finance.wallet_balances to service_role;
grant SELECT on table finance.wallet_opening_requests to authenticated;
grant DELETE on table finance.wallet_opening_requests to service_role;
grant INSERT on table finance.wallet_opening_requests to service_role;
grant REFERENCES on table finance.wallet_opening_requests to service_role;
grant SELECT on table finance.wallet_opening_requests to service_role;
grant TRIGGER on table finance.wallet_opening_requests to service_role;
grant TRUNCATE on table finance.wallet_opening_requests to service_role;
grant UPDATE on table finance.wallet_opening_requests to service_role;
grant SELECT on table finance.wallets to authenticated;
grant DELETE on table finance.wallets to service_role;
grant INSERT on table finance.wallets to service_role;
grant REFERENCES on table finance.wallets to service_role;
grant SELECT on table finance.wallets to service_role;
grant TRIGGER on table finance.wallets to service_role;
grant TRUNCATE on table finance.wallets to service_role;
grant UPDATE on table finance.wallets to service_role;
grant SELECT on table identity.addiba_ids to authenticated;
grant DELETE on table identity.addiba_ids to service_role;
grant INSERT on table identity.addiba_ids to service_role;
grant REFERENCES on table identity.addiba_ids to service_role;
grant SELECT on table identity.addiba_ids to service_role;
grant TRIGGER on table identity.addiba_ids to service_role;
grant TRUNCATE on table identity.addiba_ids to service_role;
grant UPDATE on table identity.addiba_ids to service_role;
grant DELETE on table identity.admin_decision_approvals to service_role;
grant INSERT on table identity.admin_decision_approvals to service_role;
grant REFERENCES on table identity.admin_decision_approvals to service_role;
grant SELECT on table identity.admin_decision_approvals to service_role;
grant TRIGGER on table identity.admin_decision_approvals to service_role;
grant TRUNCATE on table identity.admin_decision_approvals to service_role;
grant UPDATE on table identity.admin_decision_approvals to service_role;
grant DELETE on table identity.admin_members to service_role;
grant INSERT on table identity.admin_members to service_role;
grant REFERENCES on table identity.admin_members to service_role;
grant SELECT on table identity.admin_members to service_role;
grant TRIGGER on table identity.admin_members to service_role;
grant TRUNCATE on table identity.admin_members to service_role;
grant UPDATE on table identity.admin_members to service_role;
grant SELECT on table identity.businesses to authenticated;
grant DELETE on table identity.businesses to service_role;
grant INSERT on table identity.businesses to service_role;
grant REFERENCES on table identity.businesses to service_role;
grant SELECT on table identity.businesses to service_role;
grant TRIGGER on table identity.businesses to service_role;
grant TRUNCATE on table identity.businesses to service_role;
grant UPDATE on table identity.businesses to service_role;
grant SELECT on table identity.profiles to authenticated;
grant DELETE on table identity.profiles to service_role;
grant INSERT on table identity.profiles to service_role;
grant REFERENCES on table identity.profiles to service_role;
grant SELECT on table identity.profiles to service_role;
grant TRIGGER on table identity.profiles to service_role;
grant TRUNCATE on table identity.profiles to service_role;
grant UPDATE on table identity.profiles to service_role;
grant DELETE on table payments.connect_api_events to service_role;
grant INSERT on table payments.connect_api_events to service_role;
grant REFERENCES on table payments.connect_api_events to service_role;
grant SELECT on table payments.connect_api_events to service_role;
grant TRIGGER on table payments.connect_api_events to service_role;
grant TRUNCATE on table payments.connect_api_events to service_role;
grant UPDATE on table payments.connect_api_events to service_role;
grant DELETE on table payments.connect_clients to service_role;
grant INSERT on table payments.connect_clients to service_role;
grant REFERENCES on table payments.connect_clients to service_role;
grant SELECT on table payments.connect_clients to service_role;
grant TRIGGER on table payments.connect_clients to service_role;
grant TRUNCATE on table payments.connect_clients to service_role;
grant UPDATE on table payments.connect_clients to service_role;
grant SELECT on table payments.disputes to authenticated;
grant DELETE on table payments.disputes to service_role;
grant INSERT on table payments.disputes to service_role;
grant REFERENCES on table payments.disputes to service_role;
grant SELECT on table payments.disputes to service_role;
grant TRIGGER on table payments.disputes to service_role;
grant TRUNCATE on table payments.disputes to service_role;
grant UPDATE on table payments.disputes to service_role;
grant DELETE on table payments.merchant_settlements to service_role;
grant INSERT on table payments.merchant_settlements to service_role;
grant REFERENCES on table payments.merchant_settlements to service_role;
grant SELECT on table payments.merchant_settlements to service_role;
grant TRIGGER on table payments.merchant_settlements to service_role;
grant TRUNCATE on table payments.merchant_settlements to service_role;
grant UPDATE on table payments.merchant_settlements to service_role;
grant SELECT on table payments.payment_orders to authenticated;
grant DELETE on table payments.payment_orders to service_role;
grant INSERT on table payments.payment_orders to service_role;
grant REFERENCES on table payments.payment_orders to service_role;
grant SELECT on table payments.payment_orders to service_role;
grant TRIGGER on table payments.payment_orders to service_role;
grant TRUNCATE on table payments.payment_orders to service_role;
grant UPDATE on table payments.payment_orders to service_role;
grant DELETE on table payments.provider_accounts to service_role;
grant INSERT on table payments.provider_accounts to service_role;
grant REFERENCES on table payments.provider_accounts to service_role;
grant SELECT on table payments.provider_accounts to service_role;
grant TRIGGER on table payments.provider_accounts to service_role;
grant TRUNCATE on table payments.provider_accounts to service_role;
grant UPDATE on table payments.provider_accounts to service_role;
grant DELETE on table payments.provider_adapter_configs to service_role;
grant INSERT on table payments.provider_adapter_configs to service_role;
grant REFERENCES on table payments.provider_adapter_configs to service_role;
grant SELECT on table payments.provider_adapter_configs to service_role;
grant TRIGGER on table payments.provider_adapter_configs to service_role;
grant TRUNCATE on table payments.provider_adapter_configs to service_role;
grant UPDATE on table payments.provider_adapter_configs to service_role;
grant DELETE on table payments.provider_events to service_role;
grant INSERT on table payments.provider_events to service_role;
grant REFERENCES on table payments.provider_events to service_role;
grant SELECT on table payments.provider_events to service_role;
grant TRIGGER on table payments.provider_events to service_role;
grant TRUNCATE on table payments.provider_events to service_role;
grant UPDATE on table payments.provider_events to service_role;
grant DELETE on table payments.reconciliation_batches to service_role;
grant INSERT on table payments.reconciliation_batches to service_role;
grant REFERENCES on table payments.reconciliation_batches to service_role;
grant SELECT on table payments.reconciliation_batches to service_role;
grant TRIGGER on table payments.reconciliation_batches to service_role;
grant TRUNCATE on table payments.reconciliation_batches to service_role;
grant UPDATE on table payments.reconciliation_batches to service_role;
grant DELETE on table payments.reconciliation_items to service_role;
grant INSERT on table payments.reconciliation_items to service_role;
grant REFERENCES on table payments.reconciliation_items to service_role;
grant SELECT on table payments.reconciliation_items to service_role;
grant TRIGGER on table payments.reconciliation_items to service_role;
grant TRUNCATE on table payments.reconciliation_items to service_role;
grant UPDATE on table payments.reconciliation_items to service_role;

-- SECURITY HARDENING APPLIED AFTER SNAPSHOT CAPTURE (2026-12-09)
-- Keep the ledger guard callable by PostgreSQL trigger execution only.
-- It is not a client-facing RPC.
revoke all on function finance.guard_posting() from public, anon, authenticated;
