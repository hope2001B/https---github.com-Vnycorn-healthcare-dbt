
    
    

select
    insurance_plan_sk as unique_field,
    count(*) as n_records

from "healthcare"."dev_marts"."dim_insurance_plan"
where insurance_plan_sk is not null
group by insurance_plan_sk
having count(*) > 1


