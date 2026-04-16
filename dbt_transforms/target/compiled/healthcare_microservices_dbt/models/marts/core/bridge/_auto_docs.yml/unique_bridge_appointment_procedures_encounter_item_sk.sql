
    
    

select
    encounter_item_sk as unique_field,
    count(*) as n_records

from "healthcare"."dev_marts"."bridge_appointment_procedures"
where encounter_item_sk is not null
group by encounter_item_sk
having count(*) > 1


