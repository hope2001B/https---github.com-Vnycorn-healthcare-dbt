
    
    

select
    restaurant_id as unique_field,
    count(*) as n_records

from "food_delivery"."dev_marts"."dim_hospital"
where restaurant_id is not null
group by restaurant_id
having count(*) > 1


