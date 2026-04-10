
  
    
    

    create  table
      "food_delivery"."dev_marts"."dim_healthcare_fee_type__dbt_tmp"
  
    as (
      

/*
    Fee Type Dimension

    All fee types collected across payment processing and platform operations.

    Grain: One row per distinct fee type
*/

with payment_fee_types as (
    select distinct
        fee_type,
        'payment' as fee_source,
        null::varchar as charged_to
    from "food_delivery"."dev_staging"."stg_claims__claim_processing_fees"
    where fee_type is not null
),

platform_fee_types as (
    select distinct
        fee_type,
        'platform' as fee_source,
        'patient' as charged_to
    from "food_delivery"."dev_staging"."stg_platform__healthcare_platform_fees"
    where fee_type is not null
),

combined as (
    select fee_type, fee_source, null::varchar as charged_to from payment_fee_types
    union
    select fee_type, fee_source, null::varchar as charged_to from platform_fee_types
),

final as (
    select
        


    MD5(
        COALESCE(CAST(fee_type AS VARCHAR), '_NULL_') || '||' || 
        COALESCE(CAST(fee_source AS VARCHAR), '_NULL_')
    )

 as fee_type_sk,
        fee_type,
        fee_source,
        null::varchar as charged_to,
        case
            when lower(fee_type) like '%encounter%' then 'encounter'
            when lower(fee_type) like '%service%' then 'Service'
            when lower(fee_type) like '%processing%' then 'Payment Processing'
            when lower(fee_type) like '%small%encounter%' then 'Small encounter'
            when lower(fee_type) like '%surge%' then 'Surge'
            when lower(fee_type) like '%platform%' then 'Platform'
            when lower(fee_type) like '%merchant%' or lower(fee_type) like '%facility%' then 'Merchant'
            else 'Other'
        end as fee_category,
        case
            when fee_source = 'payment' then 'Revenue from payment processing'
            when fee_source = 'platform' then 'Revenue from platform operations'
            else 'Other revenue'
        end as fee_description,
        current_timestamp as dbt_updated_at
    from combined
)

select * from final
    );
  
  