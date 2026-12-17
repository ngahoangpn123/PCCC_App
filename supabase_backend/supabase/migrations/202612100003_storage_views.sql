begin;
insert into storage.buckets(id,name,public,file_size_limit) values('facility-documents','facility-documents',false,52428800);
create function public.document_access(path text, writing boolean) returns boolean language sql stable security definer set search_path='' as $$
select exists(select 1 from public.dossier_files f join public.dossier_versions v on v.id=f.version_id join public.dossiers d on d.id=v.dossier_id join public.template_parts t on t.id=f.part_id and t.template_id=d.template_id where f.object_path=path and public.has_facility_role(f.facility_id,case when writing then array['owner','pccc_officer'] else array['owner','pccc_officer','team_lead','equipment_manager'] end))
or exists(select 1 from public.activity_files f where f.object_path=path and public.has_facility_role(f.facility_id,case when writing then array['owner','pccc_officer'] else array['owner','pccc_officer','team_lead','equipment_manager'] end));
$$;
revoke all on function public.document_access(text,boolean) from public;
grant execute on function public.document_access(text,boolean) to authenticated;
create policy pccc_document_read on storage.objects for select to authenticated using(bucket_id='facility-documents' and public.document_access(name,false));
create policy pccc_document_insert on storage.objects for insert to authenticated with check(bucket_id='facility-documents' and public.document_access(name,true));
-- Không cấp UPDATE/DELETE: giữ nguyên tệp gốc. Dọn tệp lỗi bằng backend quản trị.
create view public.calendar_events with (security_invoker=true) as
select facility_id,id as source_id,'dossier'::text as source_type,due_date as event_date,'deadline'::text as event_kind,'Hạn hồ sơ'::text as title from public.dossiers where applicability='applicable' and due_date is not null
union all select facility_id,id,'equipment',next_check_date,'deadline',name from public.equipment where next_check_date is not null
union all select facility_id,id,'training_session',(starts_at at time zone 'Asia/Ho_Chi_Minh')::date,'activity',title from public.training_sessions
union all select facility_id,id,'drill',(starts_at at time zone 'Asia/Ho_Chi_Minh')::date,'activity','Thực tập phương án' from public.drills
union all select facility_id,id,'fix_task',due_date,'deadline',description from public.fix_tasks where due_date is not null;
create view public.responsibility_status with (security_invoker=true) as select r.*,case when applicability<>'applicable' then applicability when completed_at is not null then 'completed' when due_date < (now() at time zone 'Asia/Ho_Chi_Minh')::date then 'overdue' else 'pending' end as status from public.responsibility_instances r;
create view public.responsibility_progress with (security_invoker=true) as select facility_id,count(*) filter(where applicability='applicable') as applicable_count,count(*) filter(where status='completed') as completed_count,count(*) filter(where status='overdue') as overdue_count,count(*) filter(where status='pending') as pending_count,count(*) filter(where applicability='unknown') as unknown_count from public.responsibility_status group by facility_id;
revoke all on public.calendar_events,public.responsibility_status,public.responsibility_progress from anon,authenticated;
grant select on public.calendar_events,public.responsibility_status,public.responsibility_progress to authenticated;
create index dossiers_due_idx on public.dossiers(facility_id,due_date);
create index training_sessions_date_idx on public.training_sessions(facility_id,starts_at);
create index notifications_read_idx on public.notifications(facility_id,user_id,read_at);
commit;
