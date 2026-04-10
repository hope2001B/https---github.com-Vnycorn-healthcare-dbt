
    
    

select
    patient_id as unique_field,
    count(*) as n_records

from "food_delivery"."raw_patient"."patients"
where patient_id is not null
group by patient_id
having count(*) > 1


