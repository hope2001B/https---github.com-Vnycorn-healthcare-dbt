
    
    

select
    resolution_sk as unique_field,
    count(*) as n_records

from "healthcare"."dev_marts"."fct_grievance_resolutions"
where resolution_sk is not null
group by resolution_sk
having count(*) > 1


