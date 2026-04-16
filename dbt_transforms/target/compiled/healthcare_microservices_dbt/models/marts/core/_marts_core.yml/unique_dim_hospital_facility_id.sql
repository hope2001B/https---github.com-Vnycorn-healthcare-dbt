
    
    

select
    facility_id as unique_field,
    count(*) as n_records

from "healthcare"."dev_marts"."dim_hospital"
where facility_id is not null
group by facility_id
having count(*) > 1


