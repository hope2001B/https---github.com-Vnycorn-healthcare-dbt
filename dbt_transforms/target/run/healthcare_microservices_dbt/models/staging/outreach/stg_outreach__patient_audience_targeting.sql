
  
  create view "healthcare"."dev_staging"."stg_outreach__patient_audience_targeting__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_MARKETING"."audience_targeting"
),
renamed as (
    select
        targeting_id,
        segment_id,
        customer_id          as patient_id,
        added_at,
        removed_at,
        is_active
    from source
)

select * from renamed
  );
