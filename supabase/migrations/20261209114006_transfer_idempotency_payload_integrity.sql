-- Migration generated from the verified deployed function definition.
-- Transfer requests remain requests only; this does not post ledger entries.
create or replace function finance.request_internal_transfer(
  p_user_id uuid,
  p_sender_wallet_id uuid,
  p_recipient_wallet_id uuid,
  p_amount_minor bigint,
  p_currency_code character,
  p_idempotency_key text
)
returns jsonb
language plpgsql
security definer
set search_path to ''
as $function$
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

  perform pg_advisory_xact_lock(hashtextextended('transfer-idem:' || p_idempotency_key, 0));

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
$function$;
