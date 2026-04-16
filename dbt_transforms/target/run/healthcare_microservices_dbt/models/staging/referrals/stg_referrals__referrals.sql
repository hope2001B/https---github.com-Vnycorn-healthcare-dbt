
  
  create view "healthcare"."dev_staging"."stg_referrals__referrals__dbt_tmp" as (
    
with source as (select * from "healthcare"."RAW_LOGISTICS"."deliveries"),
renamed as (
    select
        delivery_id as referral_id,
        'TEST_CUSTOMER'::varchar as patient_id,
        driver_id as referring_provider_id,
        null::varchar as referred_provider_id,
        null::varchar as referred_hospital_id,
        order_id as original_appointment_id,
        null::varchar as new_appointment_id,
        null::varchar as referral_type,
        null::varchar as specialty_referred_to,
        null::varchar as referral_reason,
        null::varchar as urgency_level,
        null::varchar as restriction_type,
        null::varchar as referral_status,
        pickup_time as referral_date,
        null::date as expiry_date,
        null::date as accepted_date,
        null::date as completed_date,
        null::varchar as encounter_status,
        null::timestamp as created_at,
        null::timestamp as updated_at
    from source)
select * from renamed
  );
