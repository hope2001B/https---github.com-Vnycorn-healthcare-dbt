
  
  create view "healthcare"."dev_staging"."stg_hospital__hospital_billing_rates_hist__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_RESTAURANT"."restaurant_commission_history"
),
renamed as (
    select
        history_id,
        restaurant_id        as facility_id,
        tier_id,
        commission_rate,
        effective_from,
        effective_to,
        change_reason,
        changed_by,
        created_at
    from source
)

select * from renamed
  );
