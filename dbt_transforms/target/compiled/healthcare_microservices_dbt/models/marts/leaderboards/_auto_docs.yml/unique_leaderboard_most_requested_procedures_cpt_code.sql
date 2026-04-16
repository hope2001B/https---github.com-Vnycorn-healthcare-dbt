
    
    

select
    cpt_code as unique_field,
    count(*) as n_records

from "healthcare"."dev_marts"."leaderboard_most_requested_procedures"
where cpt_code is not null
group by cpt_code
having count(*) > 1


