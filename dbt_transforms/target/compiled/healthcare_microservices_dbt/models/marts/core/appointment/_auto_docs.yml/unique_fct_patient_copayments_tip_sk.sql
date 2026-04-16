
    
    

select
    tip_sk as unique_field,
    count(*) as n_records

from "healthcare"."dev_marts"."fct_patient_copayments"
where tip_sk is not null
group by tip_sk
having count(*) > 1


