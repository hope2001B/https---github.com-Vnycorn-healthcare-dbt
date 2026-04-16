
    
    

select
    stub_col as unique_field,
    count(*) as n_records

from "healthcare"."dev_marts"."agg_encounter_by_service_area"
where stub_col is not null
group by stub_col
having count(*) > 1


