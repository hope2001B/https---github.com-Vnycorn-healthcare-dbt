
    
    

select
    provider_id as unique_field,
    count(*) as n_records

from "healthcare"."dev_marts"."fct_provider_compensation"
where provider_id is not null
group by provider_id
having count(*) > 1


