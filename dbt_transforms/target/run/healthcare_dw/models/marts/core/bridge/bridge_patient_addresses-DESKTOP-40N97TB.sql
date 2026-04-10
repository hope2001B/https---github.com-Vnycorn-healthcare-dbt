
  
    
    

    create  table
      "food_delivery"."dev_marts"."bridge_patient_addresses__dbt_tmp"
  
    as (
      

/*
    patient Addresses Bridge Table

    Bridge table linking patients to their encounter and billing addresses.

    Grain: One row per patient-address combination
*/

with patient_addresses as (
    select * from "food_delivery"."dev_staging"."stg_patient__patient_addresses"
),

patients as (
    select * from "food_delivery"."dev_staging"."stg_patient__patients"
),

final as (
    select
        -- Surrogate key
        md5(cast(coalesce(cast(ca.address_id as TEXT), '_dbt_utils_surrogate_key_null_') as TEXT)) as patient_address_sk,
        ca.address_id,

        -- Foreign keys
        md5(cast(coalesce(cast(ca.customer_id as TEXT), '_dbt_utils_surrogate_key_null_') as TEXT)) as patient_sk,
        ca.customer_id,

        -- patient context
        concat(c.first_name, ' ', c.last_name) as patient_name,
        c.account_status as patient_status,

        -- Address details
        ca.address_type,
        ca.event_data,
        ca.language_preference,
        ca.city,
        ca.state,
        ca.postal_code,
        ca.country,
        null::numeric,
        null::numeric,

        -- Address label
        null::varchar as address_label,

        -- Address classification
        case
            when ca.address_type = 'encounter' then 'encounter Address'
            when ca.address_type = 'billing' then 'Billing Address'
            when ca.address_type = 'home' then 'Home Address'
            when ca.address_type = 'work' then 'Work Address'
            else 'Other'
        end as address_category,

        -- Flags
        null::boolean,
        case when null::numeric is not null and null::numeric is not null then true else false end as has_coordinates,
        case when ca.language_preference is not null and ca.language_preference != '' then true else false end as has_address_line2,

        -- Temporal attributes
        ca.created_at,
        ca.updated_at,

        -- Metadata
        current_timestamp as dbt_updated_at

    from patient_addresses ca
    left join patients c on ca.customer_id = c.customer_id
)

select * from final
    );
  
  