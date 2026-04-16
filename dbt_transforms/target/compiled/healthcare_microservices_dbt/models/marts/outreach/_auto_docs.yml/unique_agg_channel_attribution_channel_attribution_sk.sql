
    
    

select
    channel_attribution_sk as unique_field,
    count(*) as n_records

from "healthcare"."dev_marts"."agg_channel_attribution"
where channel_attribution_sk is not null
group by channel_attribution_sk
having count(*) > 1


