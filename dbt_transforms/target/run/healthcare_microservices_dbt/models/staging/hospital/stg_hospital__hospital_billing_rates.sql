
  
  create view "healthcare"."dev_staging"."stg_hospital__hospital_billing_rates__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_RESTAURANT"."restaurant_commissions"
),
renamed as (
    select
        commission_id,
        restaurant_id        as facility_id,
        order_id             as appointment_id,
        order_amount,
        commission_rate,
        commission_amount,
        commission_type,
        effective_date,
        created_at
    from source
)

select * from renamed
  );
