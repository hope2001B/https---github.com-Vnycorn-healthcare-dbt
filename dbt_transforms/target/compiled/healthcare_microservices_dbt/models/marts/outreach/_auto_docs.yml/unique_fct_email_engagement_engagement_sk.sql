
    
    

select
    engagement_sk as unique_field,
    count(*) as n_records

from "healthcare"."dev_marts"."fct_email_engagement"
where engagement_sk is not null
group by engagement_sk
having count(*) > 1


