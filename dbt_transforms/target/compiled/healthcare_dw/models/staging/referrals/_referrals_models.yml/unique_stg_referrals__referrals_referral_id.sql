
    
    

select
    referral_id as unique_field,
    count(*) as n_records

from "food_delivery"."dev_staging"."stg_referrals__referrals"
where referral_id is not null
group by referral_id
having count(*) > 1


