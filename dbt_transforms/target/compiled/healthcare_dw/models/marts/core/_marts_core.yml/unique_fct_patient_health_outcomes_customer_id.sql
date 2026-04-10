
    
    

select
    customer_id as unique_field,
    count(*) as n_records

from "food_delivery"."dev_marts"."fct_patient_health_outcomes"
where customer_id is not null
group by customer_id
having count(*) > 1


