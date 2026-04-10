
  
    
    

    create  table
      "food_delivery"."dev_marts"."agg_wait_time_accuracy_daily__dbt_tmp"
  
    as (
      

/*
    Daily ETA Prediction Accuracy Aggregation

    Aggregates ETA prediction performance at the daily level for
    model monitoring, accuracy trending, and prediction improvement.

    Grain: One row per day
*/

with eta_predictions as (
    select * from "food_delivery"."dev_staging"."stg_appointments__appointments"
),

final as (
    select
        -- Primary key
        md5(cast(coalesce(cast(date(prediction_made_at) as TEXT), '_dbt_utils_surrogate_key_null_') as TEXT)) as eta_accuracy_daily_sk,

        -- Date key
        date(prediction_made_at) as prediction_date,

        -- Volume
        count(*) as total_predictions,
        count(case when actual_duration_minutes is not null then 1 end) as predictions_with_actuals,

        -- Accuracy metrics
        round(avg(predicted_eta_minutes), 2) as avg_predicted_eta_minutes,
        round(avg(actual_duration_minutes), 2) as avg_actual_eta_minutes,

        -- Error metrics
        round(avg(predicted_eta_minutes - actual_duration_minutes), 2) as avg_bias_minutes,
        round(avg(abs(predicted_eta_minutes - actual_duration_minutes)), 2) as mean_absolute_error_minutes,
        round(sqrt(avg(power(predicted_eta_minutes - actual_duration_minutes, 2))), 2) as rmse_minutes,
        round(percentile_cont(0.50) within group (order by abs(predicted_eta_minutes - actual_duration_minutes)), 2) as median_absolute_error_minutes,
        round(percentile_cont(0.95) within group (order by abs(predicted_eta_minutes - actual_duration_minutes)), 2) as p95_absolute_error_minutes,

        -- Percentage error
        round(avg(


    CASE
        WHEN nullif(actual_duration_minutes, 0) IS NULL OR nullif(actual_duration_minutes, 0) = 0
        THEN 0
        ELSE CAST(abs(predicted_eta_minutes - actual_duration_minutes) AS DOUBLE) / CAST(nullif(actual_duration_minutes, 0) AS DOUBLE)
    END

) * 100, 2) as mean_absolute_pct_error,

        -- Accuracy buckets (within X minutes)
        count(case when abs(predicted_eta_minutes - actual_duration_minutes) <= 5 then 1 end) as within_5_min,
        count(case when abs(predicted_eta_minutes - actual_duration_minutes) <= 10 then 1 end) as within_10_min,
        count(case when abs(predicted_eta_minutes - actual_duration_minutes) <= 15 then 1 end) as within_15_min,

        -- Accuracy rates
        round(


    ROUND(
        CASE
            WHEN count(case when actual_duration_minutes is not null then 1 end) IS NULL OR count(case when actual_duration_minutes is not null then 1 end) = 0
            THEN 0
            ELSE (CAST(count(case when abs(predicted_eta_minutes - actual_duration_minutes) <= 5 then 1 end) AS DOUBLE) / CAST(count(case when actual_duration_minutes is not null then 1 end) AS DOUBLE)) * 100
        END,
        2
    )

, 2) as accuracy_within_5_min_pct,
        round(


    ROUND(
        CASE
            WHEN count(case when actual_duration_minutes is not null then 1 end) IS NULL OR count(case when actual_duration_minutes is not null then 1 end) = 0
            THEN 0
            ELSE (CAST(count(case when abs(predicted_eta_minutes - actual_duration_minutes) <= 10 then 1 end) AS DOUBLE) / CAST(count(case when actual_duration_minutes is not null then 1 end) AS DOUBLE)) * 100
        END,
        2
    )

, 2) as accuracy_within_10_min_pct,

        -- Over/under prediction
        count(case when predicted_eta_minutes > actual_duration_minutes then 1 end) as over_predictions,
        count(case when predicted_eta_minutes < actual_duration_minutes then 1 end) as under_predictions,
        count(case when predicted_eta_minutes = actual_duration_minutes then 1 end) as exact_predictions,

        -- Metadata
        current_timestamp as dbt_updated_at

    from eta_predictions
    where prediction_made_at is not null
    group by date(prediction_made_at)
)

select * from final
    );
  
  