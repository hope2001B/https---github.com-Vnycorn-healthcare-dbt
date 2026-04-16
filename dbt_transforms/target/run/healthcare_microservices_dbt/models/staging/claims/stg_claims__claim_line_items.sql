
  
  create view "healthcare"."dev_staging"."stg_claims__claim_line_items__dbt_tmp" as (
    
with source as (select * from "healthcare"."RAW_PLATFORM"."order_items"),
renamed as (
    select
        order_item_id as claim_line_id,
        order_id as claim_id,
        menu_item_id as cpt_code,
        null::varchar as patient_id,
        null::varchar as restriction_type,
        null::varchar as icd_description,
        null::varchar as cpt_description,
        null::varchar as revenue_code,
        null::varchar as modifier_code,
        null::date as service_date,
        null::varchar as service_description,
        quantity as units_of_service,
        null::varchar as place_of_service,
        unit_price as line_billed_amount,
        null::numeric as line_allowed_amount,
        null::numeric as line_insurance_paid,
        null::numeric as line_patient_paid,
        null::varchar as line_status,
        null::varchar as denial_reason,
        created_at,
        null::timestamp as updated_at
    from source)
select * from renamed
  );
