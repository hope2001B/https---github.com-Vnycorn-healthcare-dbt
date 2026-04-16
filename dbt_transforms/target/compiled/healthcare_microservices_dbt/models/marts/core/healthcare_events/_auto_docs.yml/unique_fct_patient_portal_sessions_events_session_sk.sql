
    
    

select
    session_sk as unique_field,
    count(*) as n_records

from "healthcare"."dev_marts"."fct_patient_portal_sessions_events"
where session_sk is not null
group by session_sk
having count(*) > 1


