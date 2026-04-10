
    
    

select
    reason_id as unique_field,
    count(*) as n_records

from "food_delivery"."dev_staging"."stg_platform__appointment_cancellation_reasons"
where reason_id is not null
group by reason_id
having count(*) > 1


