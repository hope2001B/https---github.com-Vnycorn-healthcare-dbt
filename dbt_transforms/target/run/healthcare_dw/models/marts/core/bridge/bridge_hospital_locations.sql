
  
    
    

    create  table
      "food_delivery"."dev_marts"."bridge_hospital_locations__dbt_tmp"
  
    as (
      

/*
    facility Locations Bridge Table

    Bridge table linking facilities to their physical locations with geographic details.

    Grain: One row per facility-location combination
*/

with facility_locations as (
    select * from "food_delivery"."dev_staging"."stg_hospital__hospital_locations"
),

facilities as (
    select * from "food_delivery"."dev_staging"."stg_hospital__hospitals"
),

final as (
    select
        -- Surrogate key
        md5(cast(coalesce(cast(rl.location_id as TEXT), '_dbt_utils_surrogate_key_null_') as TEXT)) as facility_location_sk,
        rl.location_id,

        -- Foreign keys
        md5(cast(coalesce(cast(rl.restaurant_id as TEXT), '_dbt_utils_surrogate_key_null_') as TEXT)) as facility_sk,
        rl.restaurant_id,

        -- facility context
        r.restaurant_name,
        cast(null as varchar),
        cast(null as varchar) as facility_status,

        -- Location details
        rl.address_line1,
        rl.address_line2,
        rl.city,
        rl.state,
        rl.postal_code,
        rl.country,
        rl.latitude,
        rl.longitude,

        -- Location attributes
        rl.is_primary,
        rl.is_active as location_is_active,

        -- Geographic classification
        case
            when rl.latitude is not null and rl.longitude is not null then true
            else false
        end as has_coordinates,

        -- Flags
        case when rl.is_primary then true else false end as is_primary_location,
        case when rl.is_active then true else false end as is_active_location,

        -- Temporal attributes
        rl.created_at,
        rl.updated_at,

        -- Metadata
        current_timestamp as dbt_updated_at

    from facility_locations rl
    left join facilities r on rl.restaurant_id = r.restaurant_id
)

select * from final
    );
  
  