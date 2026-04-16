
  
  create view "healthcare"."dev_staging"."stg_patient__patient_account_credits__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_CUSTOMER"."customer_credits"
),
renamed as (
    select
        credit_id,
        customer_id          as patient_id,
        credit_type,
        amount,
        balance,
        currency,
        source,
        source_id,
        description,
        expires_at,
        is_active,
        created_at,
        updated_at
    from source
)

select * from renamed
  );
