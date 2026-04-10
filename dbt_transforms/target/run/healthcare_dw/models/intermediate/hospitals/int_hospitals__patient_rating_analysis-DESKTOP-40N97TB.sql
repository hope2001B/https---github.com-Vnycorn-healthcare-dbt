
  
  create view "food_delivery"."dev_intermediate"."int_hospitals__patient_rating_analysis__dbt_tmp" as (
    

/*
    facility Rating Analysis

    Comprehensive rating breakdown by dimension: overall, food, service, value,
    encounter, packaging, and accuracy. Includes star distribution, review
    metrics, and trend analysis comparing recent vs prior periods.

    Grain: One row per facility
*/

with facilities as (
    select restaurant_id, null::numeric from "food_delivery"."dev_staging"."stg_hospital__hospitals"
),

ratings as (
    select * from "food_delivery"."dev_staging"."stg_hospital__hospital_ratings"
),

reviews as (
    select * from "food_delivery"."dev_staging"."stg_hospital__hospital_reviews"
),

-- Lifetime ratings
lifetime_ratings as (
    select
        restaurant_id,

        -- Volume
        count(*) as total_ratings,
        count(case when is_verified_purchase = true then 1 end) as verified_ratings,

        -- Overall
        avg(overall_rating) as avg_overall_rating,
        median(overall_rating) as median_overall_rating,
        stddev(overall_rating) as stddev_overall_rating,

        -- Dimensional
        avg(food_rating) as avg_food_rating,
        avg(service_rating) as avg_service_rating,
        avg(overall_rating) as avg_value_rating,
        avg(overall_rating) as avg_encounter_rating,
        avg(overall_rating) as avg_packaging_rating,
        avg(accuracy_rating) as avg_accuracy_rating,

        -- Star distribution
        count(case when overall_rating = 5 then 1 end) as five_star_count,
        count(case when overall_rating = 4 then 1 end) as four_star_count,
        count(case when overall_rating = 3 then 1 end) as three_star_count,
        count(case when overall_rating = 2 then 1 end) as two_star_count,
        count(case when overall_rating = 1 then 1 end) as one_star_count,

        -- Extremes
        count(case when overall_rating >= 4 then 1 end) as positive_ratings,
        count(case when overall_rating <= 2 then 1 end) as negative_ratings,

        -- Dates
        min(created_at) as first_rating_at,
        max(created_at) as last_rating_at

    from ratings
    group by restaurant_id
),

-- Recent 30 day ratings
recent_ratings as (
    select
        restaurant_id,
        count(*) as recent_total_ratings,
        avg(overall_rating) as recent_avg_overall,
        avg(food_rating) as recent_avg_food,
        avg(service_rating) as recent_avg_service,
        avg(overall_rating) as recent_avg_value,
        avg(overall_rating) as recent_avg_encounter,
        count(case when overall_rating <= 2 then 1 end) as recent_negative_ratings
    from ratings
    where created_at >= current_date - interval '30' day
    group by restaurant_id
),

-- Prior 30 days for trend
prior_ratings as (
    select
        restaurant_id,
        count(*) as prior_total_ratings,
        avg(overall_rating) as prior_avg_overall
    from ratings
    where created_at >= current_date - interval '60' day
      and created_at < current_date - interval '30' day
    group by restaurant_id
),

-- Review metrics
review_metrics as (
    select
        restaurant_id,
        count(*) as total_reviews,
        count(case when status = 'published' then 1 end) as published_reviews,
        count(case when moderation_status = 'approved' then 1 end) as approved_reviews,
        count(case when moderation_status = 'flagged' then 1 end) as flagged_reviews,
        count(case when is_anonymous = true then 1 end) as anonymous_reviews,
        sum(coalesce(helpful_count, 0)) as total_helpful_votes,
        sum(coalesce(not_helpful_count, 0)) as total_not_helpful_votes,
        avg(length(coalesce(review_text, ''))) as avg_review_length
    from reviews
    group by restaurant_id
),

final as (
    select
        r.restaurant_id,
        


    MD5(
        COALESCE(CAST(r.restaurant_id AS VARCHAR), '_NULL_')
    )

 as facility_key,

        -- Profile rating and tier
        null::numeric as profile_average_rating,
        
CASE
        WHEN null::numeric IS NULL THEN 'unrated'
        WHEN null::numeric >= 4.7 THEN 'premium'
        WHEN null::numeric >= 4.5 THEN 'excellent'
        WHEN null::numeric >= 4.0 THEN 'good'
        WHEN null::numeric >= 3.5 THEN 'average'
        ELSE 'below_average'
    END

 as profile_rating_tier,

        -- Lifetime totals
        coalesce(lr.total_ratings, 0) as total_ratings,
        coalesce(lr.verified_ratings, 0) as verified_ratings,
        


    CASE
        WHEN lr.total_ratings IS NULL OR lr.total_ratings = 0
        THEN 0
        ELSE CAST(lr.verified_ratings AS DOUBLE) / CAST(lr.total_ratings AS DOUBLE)
    END

 as verified_rating_pct,

        -- Overall lifetime
        round(lr.avg_overall_rating, 2) as avg_overall_rating,
        round(lr.median_overall_rating, 2) as median_overall_rating,
        round(lr.stddev_overall_rating, 3) as stddev_overall_rating,

        -- Dimensional lifetime
        round(lr.avg_food_rating, 2) as avg_food_rating,
        round(lr.avg_service_rating, 2) as avg_service_rating,
        round(lr.avg_value_rating, 2) as avg_value_rating,
        round(lr.avg_encounter_rating, 2) as avg_encounter_rating,
        round(lr.avg_packaging_rating, 2) as avg_packaging_rating,
        round(lr.avg_accuracy_rating, 2) as avg_accuracy_rating,

        -- Strongest and weakest dimension
        case
            greatest(
                coalesce(lr.avg_food_rating, 0),
                coalesce(lr.avg_service_rating, 0),
                coalesce(lr.avg_value_rating, 0),
                coalesce(lr.avg_encounter_rating, 0),
                coalesce(lr.avg_packaging_rating, 0),
                coalesce(lr.avg_accuracy_rating, 0)
            )
            when lr.avg_food_rating then 'food'
            when lr.avg_service_rating then 'service'
            when lr.avg_value_rating then 'value'
            when lr.avg_encounter_rating then 'encounter'
            when lr.avg_packaging_rating then 'packaging'
            when lr.avg_accuracy_rating then 'accuracy'
            else 'unknown'
        end as strongest_dimension,

        case
            least(
                coalesce(lr.avg_food_rating, 999),
                coalesce(lr.avg_service_rating, 999),
                coalesce(lr.avg_value_rating, 999),
                coalesce(lr.avg_encounter_rating, 999),
                coalesce(lr.avg_packaging_rating, 999),
                coalesce(lr.avg_accuracy_rating, 999)
            )
            when lr.avg_food_rating then 'food'
            when lr.avg_service_rating then 'service'
            when lr.avg_value_rating then 'value'
            when lr.avg_encounter_rating then 'encounter'
            when lr.avg_packaging_rating then 'packaging'
            when lr.avg_accuracy_rating then 'accuracy'
            else 'unknown'
        end as weakest_dimension,

        -- Star distribution
        coalesce(lr.five_star_count, 0) as five_star_count,
        coalesce(lr.four_star_count, 0) as four_star_count,
        coalesce(lr.three_star_count, 0) as three_star_count,
        coalesce(lr.two_star_count, 0) as two_star_count,
        coalesce(lr.one_star_count, 0) as one_star_count,

        


    CASE
        WHEN lr.total_ratings IS NULL OR lr.total_ratings = 0
        THEN 0
        ELSE CAST(lr.five_star_count AS DOUBLE) / CAST(lr.total_ratings AS DOUBLE)
    END

 as five_star_pct,
        


    CASE
        WHEN lr.total_ratings IS NULL OR lr.total_ratings = 0
        THEN 0
        ELSE CAST(lr.four_star_count AS DOUBLE) / CAST(lr.total_ratings AS DOUBLE)
    END

 as four_star_pct,
        


    CASE
        WHEN lr.total_ratings IS NULL OR lr.total_ratings = 0
        THEN 0
        ELSE CAST(lr.three_star_count AS DOUBLE) / CAST(lr.total_ratings AS DOUBLE)
    END

 as three_star_pct,
        


    CASE
        WHEN lr.total_ratings IS NULL OR lr.total_ratings = 0
        THEN 0
        ELSE CAST(lr.two_star_count AS DOUBLE) / CAST(lr.total_ratings AS DOUBLE)
    END

 as two_star_pct,
        


    CASE
        WHEN lr.total_ratings IS NULL OR lr.total_ratings = 0
        THEN 0
        ELSE CAST(lr.one_star_count AS DOUBLE) / CAST(lr.total_ratings AS DOUBLE)
    END

 as one_star_pct,

        -- Sentiment breakdown
        coalesce(lr.positive_ratings, 0) as positive_ratings,
        coalesce(lr.negative_ratings, 0) as negative_ratings,
        


    CASE
        WHEN lr.total_ratings IS NULL OR lr.total_ratings = 0
        THEN 0
        ELSE CAST(lr.positive_ratings AS DOUBLE) / CAST(lr.total_ratings AS DOUBLE)
    END

 as positive_rate,
        


    CASE
        WHEN lr.total_ratings IS NULL OR lr.total_ratings = 0
        THEN 0
        ELSE CAST(lr.negative_ratings AS DOUBLE) / CAST(lr.total_ratings AS DOUBLE)
    END

 as negative_rate,

        -- Recent (30 day) ratings
        coalesce(rr.recent_total_ratings, 0) as recent_total_ratings,
        round(rr.recent_avg_overall, 2) as recent_avg_overall,
        round(rr.recent_avg_food, 2) as recent_avg_food,
        round(rr.recent_avg_service, 2) as recent_avg_service,
        round(rr.recent_avg_value, 2) as recent_avg_value,
        round(rr.recent_avg_encounter, 2) as recent_avg_encounter,
        coalesce(rr.recent_negative_ratings, 0) as recent_negative_ratings,

        -- Trend
        round(coalesce(rr.recent_avg_overall, 0) - coalesce(pr.prior_avg_overall, 0), 2) as rating_trend_30d,
        case
            when rr.recent_avg_overall > pr.prior_avg_overall + 0.1 then 'improving'
            when rr.recent_avg_overall < pr.prior_avg_overall - 0.1 then 'declining'
            else 'stable'
        end as rating_trend_direction,

        -- Calculated tier
        
CASE
        WHEN lr.avg_overall_rating IS NULL THEN 'unrated'
        WHEN lr.avg_overall_rating >= 4.7 THEN 'premium'
        WHEN lr.avg_overall_rating >= 4.5 THEN 'excellent'
        WHEN lr.avg_overall_rating >= 4.0 THEN 'good'
        WHEN lr.avg_overall_rating >= 3.5 THEN 'average'
        ELSE 'below_average'
    END

 as calculated_rating_tier,

        -- Review metrics
        coalesce(rv.total_reviews, 0) as total_reviews,
        coalesce(rv.published_reviews, 0) as published_reviews,
        coalesce(rv.approved_reviews, 0) as approved_reviews,
        coalesce(rv.flagged_reviews, 0) as flagged_reviews,
        coalesce(rv.anonymous_reviews, 0) as anonymous_reviews,
        coalesce(rv.total_helpful_votes, 0) as total_helpful_votes,
        round(rv.avg_review_length, 0) as avg_review_length,

        -- Review engagement
        


    CASE
        WHEN lr.total_ratings IS NULL OR lr.total_ratings = 0
        THEN 0
        ELSE CAST(rv.total_reviews AS DOUBLE) / CAST(lr.total_ratings AS DOUBLE)
    END

 as review_rate,
        


    CASE
        WHEN rv.total_reviews IS NULL OR rv.total_reviews = 0
        THEN 0
        ELSE CAST(rv.total_helpful_votes AS DOUBLE) / CAST(rv.total_reviews AS DOUBLE)
    END

 as avg_helpful_votes_per_review,

        -- Date range
        lr.first_rating_at,
        lr.last_rating_at

    from facilities r
    left join lifetime_ratings lr on r.restaurant_id = lr.restaurant_id
    left join recent_ratings rr on r.restaurant_id = rr.restaurant_id
    left join prior_ratings pr on r.restaurant_id = pr.restaurant_id
    left join review_metrics rv on r.restaurant_id = rv.restaurant_id
)

select * from final
  );
