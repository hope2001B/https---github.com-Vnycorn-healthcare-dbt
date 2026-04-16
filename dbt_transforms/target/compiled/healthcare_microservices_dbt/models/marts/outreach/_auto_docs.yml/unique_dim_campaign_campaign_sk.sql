
    
    

select
    campaign_sk as unique_field,
    count(*) as n_records

from "healthcare"."dev_marts"."dim_campaign"
where campaign_sk is not null
group by campaign_sk
having count(*) > 1


