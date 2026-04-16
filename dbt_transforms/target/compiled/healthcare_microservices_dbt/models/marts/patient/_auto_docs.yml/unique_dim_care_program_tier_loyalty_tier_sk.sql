
    
    

select
    loyalty_tier_sk as unique_field,
    count(*) as n_records

from "healthcare"."dev_marts"."dim_care_program_tier"
where loyalty_tier_sk is not null
group by loyalty_tier_sk
having count(*) > 1


