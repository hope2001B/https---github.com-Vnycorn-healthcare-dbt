
    
    

select
    patient_id as unique_field,
    count(*) as n_records

from "food_delivery"."dev_marts"."fct_patient_health_outcomes"
where patient_id is not null
group by patient_id
having count(*) > 1


