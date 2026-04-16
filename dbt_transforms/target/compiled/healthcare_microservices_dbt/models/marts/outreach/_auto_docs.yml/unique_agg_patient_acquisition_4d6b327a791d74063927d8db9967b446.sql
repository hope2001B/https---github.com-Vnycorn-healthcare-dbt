
    
    

select
    acquisition_channel_sk as unique_field,
    count(*) as n_records

from "healthcare"."dev_marts"."agg_patient_acquisition_by_channel"
where acquisition_channel_sk is not null
group by acquisition_channel_sk
having count(*) > 1


