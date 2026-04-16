
    
    

select
    cohort_ltv_sk as unique_field,
    count(*) as n_records

from "healthcare"."dev_marts"."agg_patient_lifetime_value_cohort"
where cohort_ltv_sk is not null
group by cohort_ltv_sk
having count(*) > 1


