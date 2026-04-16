
  
  create view "healthcare"."dev_staging"."stg_patient__patient_insurance_subscriptions__dbt_tmp" as (
    
with source as (select * from "healthcare"."RAW_CUSTOMER"."customer_subscriptions"),
renamed as (
    select
        subscription_id, customer_id as patient_id,
        null::varchar as plan_id,
        null::varchar as stripe_subscription_id,
        plan_type as insurance_type,
        null::varchar as coverage_level,
        null::varchar as subscriber_name,
        null::varchar as subscriber_relationship,
        null::numeric as deductible_amount,
        null::numeric as deductible_met,
        null::numeric as out_of_pocket_max,
        null::numeric as out_of_pocket_met,
        null::numeric as copay_amount,
        null::numeric as coinsurance_rate,
        current_period_start as coverage_start_date,
        current_period_end as coverage_end_date,
        null::boolean as is_active,
        null::boolean as is_primary,
        null::timestamp as created_at,
        null::timestamp as updated_at
    from source)
select * from renamed
  );
