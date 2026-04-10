{% macro calculate_wait_time(distance_km, base_speed_kmh=25, congestion_multiplier=1.0, intake_time_minutes=0) %}
{#
    Calculates estimated patient wait time for healthcare encounters.

    This macro provides wait time estimates based on:
    - Distance patient needs to travel to the facility
    - Base travel speed (adjusted for urban conditions)
    - Congestion multiplier (for peak hours, weather, etc.)
    - Patient intake/registration processing time

    Args:
        distance_km: Distance patient needs to travel in kilometers (column name or expression)
        base_speed_kmh: Base travel speed in km/h (default: 25 km/h for urban travel)
        congestion_multiplier: Multiplier for traffic/congestion conditions (1.0 = normal, 1.5 = heavy congestion)
        intake_time_minutes: Additional patient intake/registration time in minutes (default: 0)

    Returns:
        Estimated patient wait/arrival time in minutes

    Notes:
        - Base speed of 25 km/h accounts for urban conditions (traffic lights, stops, navigation)
        - Add buffer time for patient check-in and triage operations
        - Congestion multiplier should increase during peak appointment hours

    Examples:
        {{ calculate_wait_time('travel_distance_km') }}
        -- Returns estimated wait/travel time in minutes with default speed

        {{ calculate_wait_time('travel_distance_km', 20, 'congestion_factor', 'estimated_intake_time') }}
        -- Returns wait time with custom parameters

    Usage in models:
        SELECT
            appointment_id,
            {{ calculate_wait_time('distance_km', 25, 1.0, 'facility_intake_time') }} as estimated_wait_minutes,
            {{ calculate_wait_time('distance_km', 25, 1.3, 'facility_intake_time') }} as peak_hour_wait_minutes
        FROM encounters
#}

    (
        -- Travel time: distance / (speed / congestion factor), converted to minutes
        ({{ distance_km }} / ({{ base_speed_kmh }} / {{ congestion_multiplier }})) * 60
        -- Add patient intake/registration time
        + {{ intake_time_minutes }}
        -- Add fixed buffer for check-in and triage operations (5 minutes)
        + 5
    )

{% endmacro %}


{% macro calculate_wait_time_with_stops(distance_km, num_referrals, base_speed_kmh=25, time_per_referral_minutes=10) %}
{#
    Calculates total wait time for patients with multiple care stops (referral pathways).

    In healthcare, patients often visit multiple departments or facilities
    (e.g., lab → imaging → specialist). This macro estimates total journey time.

    Args:
        distance_km: Total distance to travel across all stops
        num_referrals: Number of care stops/referral handoffs
        base_speed_kmh: Base travel speed
        time_per_referral_minutes: Average processing time at each care stop

    Returns:
        Total estimated patient journey time in minutes
#}

    (
        -- Travel time across all stops
        ({{ distance_km }} / {{ base_speed_kmh }}) * 60
        -- Processing time at each care stop
        + ({{ num_referrals }} * {{ time_per_referral_minutes }})
    )

{% endmacro %}


{% macro calculate_dynamic_wait_time(distance_km, hour_of_day, day_of_week, facility_condition='normal') %}
{#
    Calculates dynamic patient wait time based on time of day, day of week,
    and facility operational conditions.

    Provides more accurate wait time estimates by factoring in:
    - Peak appointment hour patterns
    - Weekend vs weekday staffing differences
    - Facility surge/emergency conditions

    Args:
        distance_km: Distance patient needs to travel
        hour_of_day: Hour of day (0-23)
        day_of_week: Day of week (1=Monday, 7=Sunday)
        facility_condition: Facility status ('normal', 'busy', 'surge', 'critical')

    Returns:
        Estimated patient wait time in minutes
#}

    {%- set peak_start = var('analysis_windows', {}).get('peak_hours_start', 9) -%}
    {%- set peak_end = var('analysis_windows', {}).get('peak_hours_end', 12) -%}
    {%- set afternoon_start = var('analysis_windows', {}).get('afternoon_peak_start', 14) -%}
    {%- set afternoon_end = var('analysis_windows', {}).get('afternoon_peak_end', 17) -%}

    (
        ({{ distance_km }} / 25.0) * 60 *  -- Base travel time in minutes
        -- Time of day multiplier
        CASE
            WHEN {{ hour_of_day }} BETWEEN {{ peak_start }} AND {{ peak_end }} THEN 1.3   -- Morning appointment rush
            WHEN {{ hour_of_day }} BETWEEN {{ afternoon_start }} AND {{ afternoon_end }} THEN 1.2  -- Afternoon rush
            WHEN {{ hour_of_day }} BETWEEN 22 AND 23 OR {{ hour_of_day }} BETWEEN 0 AND 6 THEN 0.8  -- Off-hours/emergency only
            ELSE 1.0  -- Normal hours
        END *
        -- Day of week multiplier
        CASE
            WHEN {{ day_of_week }} IN (1, 2) THEN 1.15  -- Monday/Tuesday busiest (post-weekend backlog)
            WHEN {{ day_of_week }} IN (6, 7) THEN 0.85  -- Weekend reduced scheduled appointments
            ELSE 1.0
        END *
        -- Facility condition multiplier
        CASE
            WHEN '{{ facility_condition }}' = 'busy'     THEN 1.25
            WHEN '{{ facility_condition }}' = 'surge'    THEN 1.75
            WHEN '{{ facility_condition }}' = 'critical' THEN 2.5
            ELSE 1.0  -- Normal operations
        END
        + 5  -- Fixed buffer for check-in and triage operations
    )

{% endmacro %}


{% macro wait_time_accuracy_score(estimated_minutes, actual_minutes) %}
{#
    Calculates the accuracy of a wait time prediction.

    Useful for evaluating scheduling models and operational forecasting.

    Returns a score from 0-100 where:
    - 100 = Perfect prediction
    - Score decreases as actual wait differs from estimated wait

    Args:
        estimated_minutes: The predicted patient wait time
        actual_minutes: The actual patient wait time

    Returns:
        Accuracy score (0-100)
#}

    GREATEST(
        0,
        100 - (ABS({{ actual_minutes }} - {{ estimated_minutes }}) / NULLIF({{ estimated_minutes }}, 0) * 100)
    )

{% endmacro %}

