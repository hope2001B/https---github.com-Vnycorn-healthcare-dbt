
    
    

select
    event_id as unique_field,
    count(*) as n_records

from "food_delivery"."dev_staging"."stg_appointments__appointment_reschedule_events"
where event_id is not null
group by event_id
having count(*) > 1


