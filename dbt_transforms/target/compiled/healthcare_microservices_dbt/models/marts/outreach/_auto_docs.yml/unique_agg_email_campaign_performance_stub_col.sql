
    
    

select
    stub_col as unique_field,
    count(*) as n_records

from "healthcare"."dev_marts"."agg_email_campaign_performance"
where stub_col is not null
group by stub_col
having count(*) > 1


