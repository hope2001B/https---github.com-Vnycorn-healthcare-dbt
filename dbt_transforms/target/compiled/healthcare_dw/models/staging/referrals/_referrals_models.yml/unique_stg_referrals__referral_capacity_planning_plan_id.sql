
    
    

select
    plan_id as unique_field,
    count(*) as n_records

from "food_delivery"."dev_staging"."stg_referrals__referral_capacity_planning"
where plan_id is not null
group by plan_id
having count(*) > 1


