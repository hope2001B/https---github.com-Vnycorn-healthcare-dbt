
    
    

select
    hospital_id as unique_field,
    count(*) as n_records

from "food_delivery"."dev_marts"."dim_hospital"
where hospital_id is not null
group by hospital_id
having count(*) > 1


