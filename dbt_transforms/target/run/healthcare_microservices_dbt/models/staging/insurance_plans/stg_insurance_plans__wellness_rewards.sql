
  
  create view "healthcare"."dev_staging"."stg_insurance_plans__wellness_rewards__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_PROMOTIONS"."loyalty_rewards"
),
renamed as (
    select
        reward_id,
        customer_id          as patient_id,
        tier_id,
        total_points,
        available_points,
        lifetime_points,
        created_at,
        updated_at
    from source
)

select * from renamed
  );
