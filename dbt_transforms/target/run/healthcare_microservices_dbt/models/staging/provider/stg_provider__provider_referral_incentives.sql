
  
  create view "healthcare"."dev_staging"."stg_provider__provider_referral_incentives__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_DRIVER"."driver_referral_rewards"
),
renamed as (
    select
        reward_id,
        referral_id,
        driver_id            as provider_id,
        reward_type,
        reward_amount,
        milestone,
        status,
        earned_at,
        paid_at,
        payout_id,
        created_at
    from source
)

select * from renamed
  );
