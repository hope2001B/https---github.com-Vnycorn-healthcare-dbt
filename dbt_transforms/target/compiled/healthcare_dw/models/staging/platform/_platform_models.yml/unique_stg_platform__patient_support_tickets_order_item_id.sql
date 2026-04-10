
    
    

select
    order_item_id as unique_field,
    count(*) as n_records

from "food_delivery"."dev_staging"."stg_platform__patient_support_tickets"
where order_item_id is not null
group by order_item_id
having count(*) > 1


