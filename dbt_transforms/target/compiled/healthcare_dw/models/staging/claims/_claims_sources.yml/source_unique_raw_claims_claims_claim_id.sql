
    
    

select
    claim_id as unique_field,
    count(*) as n_records

from "food_delivery"."raw_claims"."claims"
where claim_id is not null
group by claim_id
having count(*) > 1


