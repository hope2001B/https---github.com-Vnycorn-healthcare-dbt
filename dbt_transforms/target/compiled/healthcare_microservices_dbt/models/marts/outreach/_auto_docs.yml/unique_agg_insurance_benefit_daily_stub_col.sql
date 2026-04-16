
    
    

select
    stub_col as unique_field,
    count(*) as n_records

from "healthcare"."dev_marts"."agg_insurance_benefit_daily"
where stub_col is not null
group by stub_col
having count(*) > 1


