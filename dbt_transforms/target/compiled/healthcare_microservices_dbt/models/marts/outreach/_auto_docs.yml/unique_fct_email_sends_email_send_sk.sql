
    
    

select
    email_send_sk as unique_field,
    count(*) as n_records

from "healthcare"."dev_marts"."fct_email_sends"
where email_send_sk is not null
group by email_send_sk
having count(*) > 1


