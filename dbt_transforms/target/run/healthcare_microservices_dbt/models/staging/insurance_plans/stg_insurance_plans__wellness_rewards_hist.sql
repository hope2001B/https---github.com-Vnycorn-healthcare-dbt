
  
  create view "healthcare"."dev_staging"."stg_insurance_plans__wellness_rewards_hist__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_PROMOTIONS"."loyalty_rewards_hist"
),
renamed as (
    select
        hist_id,
        reward_id,
        customer_id          as patient_id,
        total_points,
        tier_id,
        valid_from,
        valid_to,
        operation
    from source
)

select * from renamed
  );
