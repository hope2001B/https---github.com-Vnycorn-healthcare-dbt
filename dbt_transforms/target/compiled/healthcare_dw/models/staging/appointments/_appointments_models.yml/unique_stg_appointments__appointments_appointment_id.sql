
    
    

select
    appointment_id as unique_field,
    count(*) as n_records

from "food_delivery"."dev_staging"."stg_appointments__appointments"
where appointment_id is not null
group by appointment_id
having count(*) > 1


