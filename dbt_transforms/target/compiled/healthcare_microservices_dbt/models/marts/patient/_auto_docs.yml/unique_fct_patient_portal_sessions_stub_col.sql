
    
    

select
    stub_col as unique_field,
    count(*) as n_records

from "healthcare"."dev_marts"."fct_patient_portal_sessions"
where stub_col is not null
group by stub_col
having count(*) > 1


