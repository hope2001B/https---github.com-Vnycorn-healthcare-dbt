
    
    

select
    channel_monthly_sk as unique_field,
    count(*) as n_records

from "healthcare"."dev_marts"."agg_channel_monthly"
where channel_monthly_sk is not null
group by channel_monthly_sk
having count(*) > 1


