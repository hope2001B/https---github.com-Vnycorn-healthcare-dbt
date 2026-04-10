{% macro generate_date_spine(start_date, end_date) %}
{#
    Generates a date spine (continuous series of dates) for building date dimensions.

    A date spine is essential for:
    - Creating complete date dimension tables
    - Filling gaps in time-series data
    - Generating calendar-based reports
    - Supporting date-based joins

    Args:
        start_date: Start date for the spine (string in 'YYYY-MM-DD' format)
        end_date: End date for the spine (string in 'YYYY-MM-DD' format)

    Returns:
        CTE that generates one row per date with comprehensive date attributes

    Generated columns:
        - date_day: The date
        - date_key: Integer key (YYYYMMDD format)
        - year, month, day: Date components
        - day_of_week: 1-7 (Monday=1)
        - day_name: Full day name
        - month_name: Full month name
        - quarter: 1-4
        - week_of_year: 1-53
        - is_weekend: Boolean
        - is_holiday: Placeholder for holiday logic

    Example:
        WITH date_spine AS (
            {{ generate_date_spine("'2020-01-01'", "'2025-12-31'") }}
        )
        SELECT * FROM date_spine

    Usage in models:
        {{ config(materialized='table') }}

        WITH date_spine AS (
            {{ generate_date_spine("'2020-01-01'", "CURRENT_DATE + INTERVAL '1 year'") }}
        )
        SELECT
            *,
            -- Add fiscal year logic
            CASE WHEN month >= 4 THEN year ELSE year - 1 END as fiscal_year
        FROM date_spine
#}

    SELECT
        date_day,
        -- Integer date key for efficient joins
        CAST(STRFTIME(date_day, '%Y%m%d') AS INTEGER) AS date_key,

        -- Date components
        YEAR(date_day) AS year,
        MONTH(date_day) AS month,
        DAY(date_day) AS day,

        -- Day of week (ISO: Monday=1, Sunday=7)
        DAYOFWEEK(date_day) AS day_of_week,
        DAYNAME(date_day) AS day_name,

        -- Month information
        MONTHNAME(date_day) AS month_name,

        -- Quarter
        QUARTER(date_day) AS quarter,

        -- Week information
        WEEKOFYEAR(date_day) AS week_of_year,
        DATE_TRUNC('week', date_day) AS week_start_date,
        DATE_TRUNC('week', date_day) + INTERVAL '6 days' AS week_end_date,

        -- Month boundaries
        DATE_TRUNC('month', date_day) AS month_start_date,
        LAST_DAY(date_day) AS month_end_date,

        -- Quarter boundaries
        DATE_TRUNC('quarter', date_day) AS quarter_start_date,
        DATE_TRUNC('quarter', date_day) + INTERVAL '3 months' - INTERVAL '1 day' AS quarter_end_date,

        -- Year boundaries
        DATE_TRUNC('year', date_day) AS year_start_date,
        DATE_TRUNC('year', date_day) + INTERVAL '1 year' - INTERVAL '1 day' AS year_end_date,

        -- Boolean flags
        CASE WHEN DAYOFWEEK(date_day) IN (6, 7) THEN TRUE ELSE FALSE END AS is_weekend,
        CASE WHEN DAYOFWEEK(date_day) NOT IN (6, 7) THEN TRUE ELSE FALSE END AS is_weekday,

        -- Relative date flags (evaluated at query time)
        date_day = CURRENT_DATE AS is_today,
        date_day = CURRENT_DATE - INTERVAL '1 day' AS is_yesterday,
        date_day >= DATE_TRUNC('week', CURRENT_DATE) AND date_day <= CURRENT_DATE AS is_current_week,
        date_day >= DATE_TRUNC('month', CURRENT_DATE) AND date_day <= CURRENT_DATE AS is_current_month,
        date_day >= DATE_TRUNC('quarter', CURRENT_DATE) AND date_day <= CURRENT_DATE AS is_current_quarter,
        date_day >= DATE_TRUNC('year', CURRENT_DATE) AND date_day <= CURRENT_DATE AS is_current_year,

        -- Days calculations
        CURRENT_DATE - date_day AS days_ago,
        date_day - DATE_TRUNC('year', date_day) + 1 AS day_of_year,

        -- Prior period dates for YoY, MoM comparisons
        date_day - INTERVAL '1 year' AS prior_year_date,
        date_day - INTERVAL '1 month' AS prior_month_date,
        date_day - INTERVAL '1 week' AS prior_week_date

    FROM (
        SELECT UNNEST(GENERATE_SERIES(
            {{ start_date }}::DATE,
            {{ end_date }}::DATE,
            INTERVAL '1 day'
        )) AS date_day
    ) dates

{% endmacro %}


{% macro generate_hour_spine() %}
{#
    Generates a 24-hour spine for hourly analysis.

    Useful for:
    - Hourly performance analysis
    - Peak hour identification
    - Service availability reporting

    Returns:
        One row per hour (0-23) with hour attributes
#}

    {%- set peak_start = var('analysis_windows', {}).get('peak_hours_start', 11) -%}
    {%- set peak_end = var('analysis_windows', {}).get('peak_hours_end', 14) -%}
    {%- set dinner_start = var('analysis_windows', {}).get('dinner_peak_start', 18) -%}
    {%- set dinner_end = var('analysis_windows', {}).get('dinner_peak_end', 21) -%}

    SELECT
        hour_of_day,
        CASE
            WHEN hour_of_day BETWEEN 0 AND 5 THEN 'late_night'
            WHEN hour_of_day BETWEEN 6 AND 10 THEN 'morning'
            WHEN hour_of_day BETWEEN 11 AND 14 THEN 'lunch'
            WHEN hour_of_day BETWEEN 15 AND 17 THEN 'afternoon'
            WHEN hour_of_day BETWEEN 18 AND 21 THEN 'dinner'
            ELSE 'evening'
        END AS day_part,
        hour_of_day BETWEEN {{ peak_start }} AND {{ peak_end }} AS is_lunch_peak,
        hour_of_day BETWEEN {{ dinner_start }} AND {{ dinner_end }} AS is_dinner_peak,
        hour_of_day BETWEEN {{ peak_start }} AND {{ peak_end }}
            OR hour_of_day BETWEEN {{ dinner_start }} AND {{ dinner_end }} AS is_peak_hour
    FROM (
        SELECT UNNEST(GENERATE_SERIES(0, 23)) AS hour_of_day
    ) hours

{% endmacro %}


{% macro generate_datetime_spine(start_datetime, end_datetime, interval_minutes=60) %}
{#
    Generates a datetime spine with configurable intervals.

    Args:
        start_datetime: Start timestamp
        end_datetime: End timestamp
        interval_minutes: Minutes between each row (default: 60)

    Returns:
        One row per interval with datetime attributes
#}

    SELECT
        datetime_value,
        DATE(datetime_value) AS date_day,
        HOUR(datetime_value) AS hour_of_day,
        MINUTE(datetime_value) AS minute_of_hour
    FROM (
        SELECT UNNEST(GENERATE_SERIES(
            {{ start_datetime }}::TIMESTAMP,
            {{ end_datetime }}::TIMESTAMP,
            INTERVAL '{{ interval_minutes }} minutes'
        )) AS datetime_value
    ) datetimes

{% endmacro %}


{% macro generate_fiscal_calendar(start_date, end_date, fiscal_year_start_month=4) %}
{#
    Generates a fiscal calendar based on a configurable fiscal year start.

    Args:
        start_date: Calendar start date
        end_date: Calendar end date
        fiscal_year_start_month: Month when fiscal year starts (default: April = 4)

    Returns:
        Date spine with fiscal year attributes
#}

    WITH base_dates AS (
        {{ generate_date_spine(start_date, end_date) }}
    )
    SELECT
        *,
        -- Fiscal year (if fiscal year starts in April, Jan-Mar belong to previous fiscal year)
        CASE
            WHEN month >= {{ fiscal_year_start_month }} THEN year
            ELSE year - 1
        END AS fiscal_year,

        -- Fiscal quarter
        CASE
            WHEN month >= {{ fiscal_year_start_month }} THEN
                ((month - {{ fiscal_year_start_month }}) / 3) + 1
            ELSE
                ((month + 12 - {{ fiscal_year_start_month }}) / 3) + 1
        END AS fiscal_quarter,

        -- Fiscal month (1-12 starting from fiscal year start)
        CASE
            WHEN month >= {{ fiscal_year_start_month }} THEN
                month - {{ fiscal_year_start_month }} + 1
            ELSE
                month + 12 - {{ fiscal_year_start_month }} + 1
        END AS fiscal_month
    FROM base_dates

{% endmacro %}

