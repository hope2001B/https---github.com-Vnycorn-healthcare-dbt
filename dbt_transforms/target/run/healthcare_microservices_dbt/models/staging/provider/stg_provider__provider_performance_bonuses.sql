
  
  create view "healthcare"."dev_staging"."stg_provider__provider_performance_bonuses__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_DRIVER"."driver_bonuses"
),
renamed as (
    select
        bonus_id,
        driver_id            as provider_id,
        bonus_type,
        bonus_name,
        bonus_amount,
        qualification_criteria,
        qualified,
        qualification_date,
        payout_id,
        status,
        expires_at,
        created_at
    from source
)

select * from renamed
  );
