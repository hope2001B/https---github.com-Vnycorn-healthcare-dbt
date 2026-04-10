
    
    

select
    claim_id as unique_field,
    count(*) as n_records

from "food_delivery"."dev_marts"."fct_claims"
where claim_id is not null
group by claim_id
having count(*) > 1


