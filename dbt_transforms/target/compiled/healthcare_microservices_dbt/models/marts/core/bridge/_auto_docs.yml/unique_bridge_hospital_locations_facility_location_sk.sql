
    
    

select
    facility_location_sk as unique_field,
    count(*) as n_records

from "healthcare"."dev_marts"."bridge_hospital_locations"
where facility_location_sk is not null
group by facility_location_sk
having count(*) > 1


