{{
    config(
        materialized='view',
        tags=['data_quality', 'business_rules', 'warning']
    )
}}

/*
    Data Quality Check: provider Rating Anomalies

    Description: Identifies providers with sudden rating changes or
    suspicious rating patterns.

    Severity: WARNING
    - Sudden drops may indicate service issues
    - Sudden spikes may indicate rating manipulation

    Remediation Steps:
    1. Review recent encounter performance
    2. Check for patient complaints
    3. Investigate if ratings appear coordinated
*/

with provider_ratings as (
    select
        provider_id,
        overall_rating,
        created_at
    from {{ ref('stg_provider__provider_ratings') }}
),

provider_rating_stats as (
    select
        provider_id,
        count(*) as total_ratings,
        avg(overall_rating) as avg_rating,
        stddev(overall_rating) as rating_stddev,
        min(overall_rating) as min_rating,
        max(overall_rating) as max_rating,
        -- Recent ratings (last 7 days)
        avg(case when created_at > current_timestamp - interval '7 days' then overall_rating end) as recent_avg,
        count(case when created_at > current_timestamp - interval '7 days' then 1 end) as recent_count,
        -- Older ratings (8-30 days ago)
        avg(case when created_at between current_timestamp - interval '30 days' and current_timestamp - interval '7 days' then overall_rating end) as older_avg
    from provider_ratings
    group by provider_id
    having count(*) >= 10
),

rating_anomalies as (
    select
        provider_id,
        total_ratings,
        round(avg_rating, 2) as overall_avg,
        round(recent_avg, 2) as recent_avg,
        round(older_avg, 2) as older_avg,
        recent_count,
        round(recent_avg - older_avg, 2) as rating_change,
        round(rating_stddev, 2) as rating_stddev,
        case
            when recent_avg - older_avg < -0.5 then 'SUDDEN_DROP'
            when recent_avg - older_avg > 0.5 and recent_count < 5 then 'SUSPICIOUS_SPIKE'
            when rating_stddev > 1.5 then 'HIGH_VARIANCE'
            when recent_avg < 3.5 and older_avg > 4.0 then 'PERFORMANCE_DECLINE'
            else null
        end as issue_type
    from provider_rating_stats
    where older_avg is not null
)

select
    'dq_provider_rating_anomalies' as check_name,
    case
        when issue_type = 'SUSPICIOUS_SPIKE' then 'WARNING'
        when issue_type = 'SUDDEN_DROP' then 'WARNING'
        when issue_type = 'PERFORMANCE_DECLINE' then 'ERROR'
        else 'INFO'
    end as severity,
    provider_id,
    total_ratings,
    overall_avg,
    recent_avg,
    older_avg,
    rating_change,
    recent_count as ratings_last_7_days,
    rating_stddev,
    issue_type,
    case
        when issue_type = 'SUDDEN_DROP' then 'Rating dropped significantly - review recent encounters'
        when issue_type = 'SUSPICIOUS_SPIKE' then 'Unusual rating improvement - verify rating authenticity'
        when issue_type = 'HIGH_VARIANCE' then 'Inconsistent ratings - provider may need training'
        when issue_type = 'PERFORMANCE_DECLINE' then 'Performance declining - intervention needed'
        else 'Monitor rating trends'
    end as remediation,
    current_timestamp as checked_at
from rating_anomalies
where issue_type is not null
order by
    case issue_type
        when 'PERFORMANCE_DECLINE' then 1
        when 'SUDDEN_DROP' then 2
        else 3
    end






