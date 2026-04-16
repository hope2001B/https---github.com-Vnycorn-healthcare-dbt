
    
    

select
    encounter_sk as unique_field,
    count(*) as n_records

from "healthcare"."dev_marts"."fct_appointments"
where encounter_sk is not null
group by encounter_sk
having count(*) > 1


