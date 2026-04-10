
    
    

select
    promo_code_id as unique_field,
    count(*) as n_records

from "food_delivery"."dev_marts"."dim_insurance_plan"
where promo_code_id is not null
group by promo_code_id
having count(*) > 1


