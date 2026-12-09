create index if not exists connect_api_events_rate_window_idx
on payments.connect_api_events (client_id, event_type, created_at desc);