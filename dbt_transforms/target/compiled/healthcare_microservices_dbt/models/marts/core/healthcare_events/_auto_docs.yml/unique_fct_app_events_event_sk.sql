
    
    

select
    event_sk as unique_field,
    count(*) as n_records

from "healthcare"."dev_marts"."fct_app_events"
where event_sk is not null
group by event_sk
having count(*) > 1


