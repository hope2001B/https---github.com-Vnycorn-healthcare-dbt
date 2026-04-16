
  
  create view "healthcare"."dev_staging"."stg_insurance_plans__new_member_promotions__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_PROMOTIONS"."new_user_promotions"
),
renamed as (
    select
        promotion_id,
        customer_id          as patient_id,
        deal_id,
        promo_code,
        is_used,
        expires_at,
        used_at,
        created_at
    from source
)

select * from renamed
  );
