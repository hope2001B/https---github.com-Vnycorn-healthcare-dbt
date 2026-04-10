
  
    
    

    create  table
      "food_delivery"."dev_marts"."dim_patient_risk_segment__dbt_tmp"
  
    as (
      

/*
    patient Segment Dimension

    Reference dimension for patient segments with membership counts.

    Grain: One row per patient segment
*/

with segments as (
    select * from "food_delivery"."dev_staging"."stg_patient__patient_risk_segments"
),

membership as (
    select
        segment_id,
        count(distinct customer_id) as current_member_count
    from "food_delivery"."dev_staging"."stg_patient__patient_risk_segment_membership"
    group by segment_id
),

final as (
    select
        md5(cast(coalesce(cast(s.segment_id as TEXT), '_dbt_utils_surrogate_key_null_') as TEXT)) as segment_sk,

        s.segment_id,
        s.segment_name,
        s.segment_type,
        s.description,
        s.is_dynamic,
        s.is_active,

        -- Membership
        coalesce(s.customer_count, 0) as defined_patient_count,
        coalesce(m.current_member_count, 0) as current_member_count,

        s.created_at,
        current_timestamp as dbt_updated_at

    from segments s
    left join membership m on s.segment_id = m.segment_id
)

select * from final
    );
  
  