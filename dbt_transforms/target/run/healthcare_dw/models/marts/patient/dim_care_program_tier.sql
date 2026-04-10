
  
    
    

    create  table
      "food_delivery"."dev_marts"."dim_care_program_tier__dbt_tmp"
  
    as (
      

/*
    Loyalty Tier Dimension

    Reference dimension for loyalty program tiers with member counts and stats.

    Grain: One row per loyalty tier
*/

with loyalty as (
    select * from "food_delivery"."dev_staging"."stg_patient__patient_care_program"
),

tier_summary as (
    select
        tier,
        count(distinct customer_id) as member_count,
        count(distinct case when is_active then customer_id end) as active_members,
        avg(total_points) as avg_total_points,
        avg(available_points) as avg_available_points,
        avg(lifetime_points) as avg_lifetime_points,
        min(member_since) as earliest_member_since,
        max(member_since) as latest_member_since
    from loyalty
    group by tier
),

final as (
    select
        md5(cast(coalesce(cast(tier as TEXT), '_dbt_utils_surrogate_key_null_') as TEXT)) as loyalty_tier_sk,

        tier as tier_name,

        -- Membership
        member_count,
        active_members,
        member_count - active_members as inactive_members,
        


    ROUND(
        CASE
            WHEN member_count IS NULL OR member_count = 0
            THEN 0
            ELSE (CAST(active_members AS DOUBLE) / CAST(member_count AS DOUBLE)) * 100
        END,
        2
    )

 as active_member_pct,

        -- Points
        avg_total_points,
        avg_available_points,
        avg_lifetime_points,

        -- Tier ranking
        case tier
            when 'platinum' then 1
            when 'gold' then 2
            when 'silver' then 3
            when 'bronze' then 4
            else 5
        end as tier_rank,

        -- Date range
        earliest_member_since,
        latest_member_since,

        current_timestamp as dbt_updated_at

    from tier_summary
)

select * from final
    );
  
  