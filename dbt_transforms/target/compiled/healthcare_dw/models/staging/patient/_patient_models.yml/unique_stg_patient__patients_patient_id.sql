
    
    

select
    patient_id as unique_field,
    count(*) as n_records

from "food_delivery"."dev_staging"."stg_patient__patients"
where patient_id is not null
group by patient_id
having count(*) > 1


