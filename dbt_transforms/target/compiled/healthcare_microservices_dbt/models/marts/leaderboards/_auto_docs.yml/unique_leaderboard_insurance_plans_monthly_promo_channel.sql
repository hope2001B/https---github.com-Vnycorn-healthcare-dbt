
    
    

select
    promo_channel as unique_field,
    count(*) as n_records

from "healthcare"."dev_marts"."leaderboard_insurance_plans_monthly"
where promo_channel is not null
group by promo_channel
having count(*) > 1


