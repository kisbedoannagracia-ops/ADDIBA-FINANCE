alter table identity.admin_decision_approvals drop constraint admin_decision_approvals_resource_type_check;
alter table identity.admin_decision_approvals add constraint admin_decision_approvals_resource_type_check check (resource_type = any (array['verification','wallet','document','connect_client']::text[]));
create or replace function payments.submit_admin_connect_client_decision(p_actor_user_id uuid,p_client_id uuid,p_decision text)
returns jsonb
language plpgsql
security definer
set search_path to ''
as $function$
declare v_pending identity.admin_decision_approvals%rowtype; v_client payments.connect_clients%rowtype; v_owner uuid;
begin
 perform identity.assert_admin(p_actor_user_id,array['super_admin','compliance_admin']);
 if p_decision not in ('approved','rejected') then raise exception 'Décision invalide'; end if;
 perform pg_advisory_xact_lock(hashtextextended('connect-client:'||p_client_id::text,0));
 select * into v_client from payments.connect_clients where id=p_client_id for update;
 if not found or v_client.status not in ('pending_review','active') then raise exception 'Clé API introuvable ou déjà traitée'; end if;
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
 update payments.connect_clients set status=case when p_decision='approved' then 'active' else 'disabled' end where id=p_client_id;
 insert into audit.events(actor_user_id,event_type,entity_schema,entity_name,entity_id,event_data) values(p_actor_user_id,'connect.key_double_reviewed','payments','connect_clients',p_client_id::text,jsonb_build_object('decision',p_decision,'first_approver',v_pending.requested_by,'second_approver',p_actor_user_id));
 return jsonb_build_object('client_id',p_client_id,'status',case when p_decision='approved' then 'active' else 'disabled' end,'double_approved',true);
end;
$function$;
revoke all on function payments.submit_admin_connect_client_decision(uuid,uuid,text) from public, anon, authenticated;
grant execute on function payments.submit_admin_connect_client_decision(uuid,uuid,text) to service_role;