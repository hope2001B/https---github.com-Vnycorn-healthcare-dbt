
    
    

select
    patient_id as unique_field,
    count(*) as n_records

from "healthcare"."dev_marts"."dim_patient_core"
where patient_id is not null
group by patient_id
having count(*) > 1


