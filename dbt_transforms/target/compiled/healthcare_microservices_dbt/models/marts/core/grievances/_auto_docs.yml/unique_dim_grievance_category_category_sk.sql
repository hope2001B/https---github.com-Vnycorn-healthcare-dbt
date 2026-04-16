
    
    

select
    category_sk as unique_field,
    count(*) as n_records

from "healthcare"."dev_marts"."dim_grievance_category"
where category_sk is not null
group by category_sk
having count(*) > 1


