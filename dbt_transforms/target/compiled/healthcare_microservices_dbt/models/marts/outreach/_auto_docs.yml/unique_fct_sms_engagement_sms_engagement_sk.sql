
    
    

select
    sms_engagement_sk as unique_field,
    count(*) as n_records

from "healthcare"."dev_marts"."fct_sms_engagement"
where sms_engagement_sk is not null
group by sms_engagement_sk
having count(*) > 1


