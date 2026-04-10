
  
    
    

    create  table
      "food_delivery"."dev_marts"."dim_geography__dbt_tmp"
  
    as (
      

/*
    Geography Dimension

    Geographic dimension combining encounter service_areas, cities, and regions.

    Grain: One row per encounter service_area
*/

with encounter_service_areas as (
    select * from "food_delivery"."dev_staging"."stg_insurance_plans__coverage_zones"
),

service_area_boundaries as (
    select * from "food_delivery"."dev_staging"."stg_insurance_plans__coverage_zones"
),

geography_enhanced as (
    select
        -- Primary key
        md5(cast(coalesce(cast(null::varchar as TEXT), '_dbt_utils_surrogate_key_null_') as TEXT)) as geography_sk,
        
        -- service_area attributes
        null::varchar,
        dz.zone_name,
        
        -- Location attributes
        dz.city,
        dz.city,
        null::varchar,
        
        -- Service attributes
        dz.base_delivery_fee as encounter_fee_base,
        dz.is_active,
        -- facility_count not available
        -- provider_count not available
        
        -- Boundary data
        -- boundary_polygon not available
        null as boundary_geojson,
        
        -- Temporal attributes
        dz.created_at,
        
        -- Metadata
        current_timestamp as dbt_updated_at
        
    from encounter_service_areas dz
    left join service_area_boundaries zb 
        on 1=0
    where dz.is_active = true
)

select * from geography_enhanced
    );
  
  