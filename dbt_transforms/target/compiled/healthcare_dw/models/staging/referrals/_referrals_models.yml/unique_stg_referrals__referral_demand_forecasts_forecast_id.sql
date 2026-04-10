
    
    

select
    forecast_id as unique_field,
    count(*) as n_records

from "food_delivery"."dev_staging"."stg_referrals__referral_demand_forecasts"
where forecast_id is not null
group by forecast_id
having count(*) > 1


