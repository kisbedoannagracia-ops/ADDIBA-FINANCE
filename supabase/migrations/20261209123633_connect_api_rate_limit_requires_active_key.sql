create or replace function payments.register_connect_api_request(p_client_id uuid)
returns uuid
language plpgsql
security definer
set search_path to ''
as $function$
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
$function$;