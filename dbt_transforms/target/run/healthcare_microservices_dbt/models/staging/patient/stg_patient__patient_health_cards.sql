
  
  create view "healthcare"."dev_staging"."stg_patient__patient_health_cards__dbt_tmp" as (
    
with source as (select * from "healthcare"."RAW_CUSTOMER"."customer_gift_cards"),
renamed as (
    select
        gift_card_id, customer_id as patient_id,
        null::varchar as card_number,
        null::varchar as currency,
        null::varchar as insurance_plan_name,
        null::varchar as stripe_subscription_id,
        null::date as issue_date,
        null::date as expiry_date,
        null::boolean as is_active,
        null::boolean as is_primary,
        purchased_at as created_at,
        null::timestamp as updated_at
    from source)
select * from renamed
  );
