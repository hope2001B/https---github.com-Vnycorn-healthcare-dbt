
    
    

select
    procedure_id as unique_field,
    count(*) as n_records

from "healthcare"."dev_marts"."leaderboard_most_requested_procedures"
where procedure_id is not null
group by procedure_id
having count(*) > 1


