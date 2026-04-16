
  
  create view "healthcare"."dev_staging"."stg_insurance_plans__member_referral_codes__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_PROMOTIONS"."referral_codes"
),
renamed as (
    select
        referral_code_id,
        program_id,
        customer_id          as patient_id,
        code,
        times_used,
        total_earned,
        created_at
    from source
)

select * from renamed
  );
