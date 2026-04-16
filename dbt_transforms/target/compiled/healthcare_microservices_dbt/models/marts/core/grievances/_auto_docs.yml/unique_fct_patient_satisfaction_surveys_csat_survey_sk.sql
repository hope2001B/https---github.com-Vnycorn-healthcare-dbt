
    
    

select
    csat_survey_sk as unique_field,
    count(*) as n_records

from "healthcare"."dev_marts"."fct_patient_satisfaction_surveys"
where csat_survey_sk is not null
group by csat_survey_sk
having count(*) > 1


