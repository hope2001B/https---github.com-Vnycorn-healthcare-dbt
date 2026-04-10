
    
    

select
    order_id as unique_field,
    count(*) as n_records

from "food_delivery"."dev_staging"."stg_platform__appointment_cancellation_reasons"
where order_id is not null
group by order_id
having count(*) > 1


