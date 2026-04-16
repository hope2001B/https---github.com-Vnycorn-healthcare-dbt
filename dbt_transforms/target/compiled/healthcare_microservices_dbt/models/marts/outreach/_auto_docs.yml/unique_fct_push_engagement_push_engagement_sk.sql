
    
    

select
    push_engagement_sk as unique_field,
    count(*) as n_records

from "healthcare"."dev_marts"."fct_push_engagement"
where push_engagement_sk is not null
group by push_engagement_sk
having count(*) > 1


