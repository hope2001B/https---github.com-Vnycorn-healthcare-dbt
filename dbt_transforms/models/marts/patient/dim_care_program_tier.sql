{{
    config(
        materialized='table',
        unique_key='loyalty_tier_sk',
        tags=['marts', 'patient', 'dimensions', 'loyalty']
    )
}}

/*
    Loyalty Tier Dimension

    Reference dimension for loyalty program tiers with member counts and stats.

    Grain: One row per loyalty tier
*/

with loyalty as (
    select * from {{ ref('stg_patient__patient_care_program') }}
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
        {{ dbt_utils.generate_surrogate_key(['tier']) }} as loyalty_tier_sk,

        tier as tier_name,

        -- Membership
        member_count,
        active_members,
        member_count - active_members as inactive_members,
        {{ safe_divide_pct('active_members', 'member_count') }} as active_member_pct,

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

