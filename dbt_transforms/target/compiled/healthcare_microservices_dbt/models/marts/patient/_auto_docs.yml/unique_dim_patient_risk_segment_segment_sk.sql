
    
    

select
    segment_sk as unique_field,
    count(*) as n_records

from "healthcare"."dev_marts"."dim_patient_risk_segment"
where segment_sk is not null
group by segment_sk
having count(*) > 1


