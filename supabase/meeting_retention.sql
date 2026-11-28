create extension if not exists pg_cron with schema pg_catalog;

do $$
declare
  existing_job record;
begin
  for existing_job in
    select jobid
    from cron.job
    where jobname = 'meeting-bookings-retention'
  loop
    perform cron.unschedule(existing_job.jobid);
  end loop;

  perform cron.schedule(
    'meeting-bookings-retention',
    '17 * * * *',
    $job$
      delete from public.meeting_bookings
      where (status = 'confirmed' and end_at <= now() - interval '7 days')
         or (status in ('cancelled', 'failed') and updated_at <= now() - interval '7 days');
    $job$
  );
end;
$$;
