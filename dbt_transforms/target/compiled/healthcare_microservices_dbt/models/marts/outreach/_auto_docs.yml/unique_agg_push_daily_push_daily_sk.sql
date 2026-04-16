
    
    

select
    push_daily_sk as unique_field,
    count(*) as n_records

from "healthcare"."dev_marts"."agg_push_daily"
where push_daily_sk is not null
group by push_daily_sk
having count(*) > 1


