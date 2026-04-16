
    
    

select
    specialty_type as unique_field,
    count(*) as n_records

from "healthcare"."dev_marts"."leaderboard_specialties_monthly"
where specialty_type is not null
group by specialty_type
having count(*) > 1


