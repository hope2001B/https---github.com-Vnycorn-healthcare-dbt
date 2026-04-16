
  
  create view "healthcare"."dev_staging"."stg_insurance_plans__plan_code_usage__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_PROMOTIONS"."promo_code_usage"
),
renamed as (
    select
        usage_id,
        promo_code_id,
        customer_id          as patient_id,
        order_id             as appointment_id,
        discount_amount,
        used_at
    from source
)

select * from renamed
  );
