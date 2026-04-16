
    
    

select
    menu_item_id as unique_field,
    count(*) as n_records

from "healthcare"."dev_marts"."leaderboard_procedures_monthly"
where menu_item_id is not null
group by menu_item_id
having count(*) > 1


