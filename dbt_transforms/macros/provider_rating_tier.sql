{% macro provider_rating_tier(rating) %}
{#
    Categorizes provider ratings into performance tiers.

    This macro classifies providers (doctors, nurses, care coordinators) based
    on their patient satisfaction ratings to support:
    - Provider incentive programs
    - Performance management
    - Appointment assignment prioritization
    - Training and coaching identification

    Tiers:
        - 'elite': Top performers, eligible for complex case assignment (>= excellent_min)
        - 'excellent': High performers, priority scheduling (>= excellent_min)
        - 'good': Solid performers, standard operations (>= good_min)
        - 'average': Acceptable, monitoring recommended (>= average_min)
        - 'poor': Below standard, coaching required (>= poor_min)
        - 'critical': Intervention required, possible review board referral (< poor_min)

    Args:
        rating: Provider patient satisfaction rating (typically 1.0 to 5.0)

    Returns:
        Tier string indicating performance level

    Thresholds (from vars):
        - excellent_min: 4.8 (default)
        - good_min: 4.5 (default)
        - average_min: 4.0 (default)
        - poor_min: 3.5 (default)

    Examples:
        {{ provider_rating_tier('average_rating') }}
        -- Returns provider tier based on their patient satisfaction rating

    Usage in models:
        SELECT
            provider_id,
            average_rating,
            {{ provider_rating_tier('average_rating') }} as performance_tier,
            CASE WHEN {{ provider_rating_tier('average_rating') }} IN ('elite', 'excellent')
                 THEN true ELSE false END as eligible_for_complex_cases
        FROM provider_metrics
#}

    {%- set thresholds = var('provider_rating_thresholds', {}) -%}
    {%- set excellent_min = thresholds.get('excellent_min', 4.8) -%}
    {%- set good_min = thresholds.get('good_min', 4.5) -%}
    {%- set average_min = thresholds.get('average_min', 4.0) -%}
    {%- set poor_min = thresholds.get('poor_min', 3.5) -%}

    CASE
        WHEN {{ rating }} IS NULL THEN 'unrated'
        WHEN {{ rating }} >= {{ excellent_min }} THEN 'elite'
        WHEN {{ rating }} >= {{ good_min }} THEN 'excellent'
        WHEN {{ rating }} >= {{ average_min }} THEN 'good'
        WHEN {{ rating }} >= {{ poor_min }} THEN 'average'
        ELSE 'critical'
    END

{% endmacro %}


{% macro provider_rating_score(rating, total_encounters, min_encounters=50) %}
{#
    Calculates a weighted provider score considering both rating and experience.

    New providers with few encounters have their scores weighted toward average
    to prevent statistical outliers from skewing rankings.

    Args:
        rating: Provider's average patient satisfaction rating
        total_encounters: Number of completed patient encounters
        min_encounters: Minimum encounters for full weight (default: 50)

    Returns:
        Weighted score from 0 to 100
#}

    CASE
        WHEN {{ total_encounters }} >= {{ min_encounters }} THEN
            -- Full weight for experienced providers
            ({{ rating }} / 5.0) * 100
        ELSE
            -- Blend with platform average (assumed 4.2) for new providers
            (({{ total_encounters }} / {{ min_encounters }}) * ({{ rating }} / 5.0) +
             (1 - {{ total_encounters }} / {{ min_encounters }}) * (4.2 / 5.0)) * 100
    END

{% endmacro %}


{% macro provider_performance_flag(rating, appointment_acceptance_rate, encounter_completion_rate, on_time_rate) %}
{#
    Generates performance flags for provider review.

    Combines multiple clinical and operational metrics to identify
    providers needing attention or recognition.

    Args:
        rating: Average patient satisfaction rating
        appointment_acceptance_rate: Rate at which provider accepts scheduled appointments (0-1)
        encounter_completion_rate: Rate of completed encounters without cancellation (0-1)
        on_time_rate: Rate of on-time appointment starts (0-1)

    Returns:
        Flag string: 'excellent', 'good', 'watch', 'warning', 'critical'
#}

    CASE
        WHEN {{ rating }} >= 4.8 AND {{ appointment_acceptance_rate }} >= 0.90
             AND {{ encounter_completion_rate }} >= 0.98 AND {{ on_time_rate }} >= 0.95
        THEN 'excellent'
        WHEN {{ rating }} >= 4.5 AND {{ appointment_acceptance_rate }} >= 0.80
             AND {{ encounter_completion_rate }} >= 0.95 AND {{ on_time_rate }} >= 0.90
        THEN 'good'
        WHEN {{ rating }} >= 4.0 AND {{ appointment_acceptance_rate }} >= 0.70
             AND {{ encounter_completion_rate }} >= 0.90 AND {{ on_time_rate }} >= 0.85
        THEN 'watch'
        WHEN {{ rating }} >= 3.5 OR {{ appointment_acceptance_rate }} >= 0.50
             OR {{ encounter_completion_rate }} >= 0.85
        THEN 'warning'
        ELSE 'critical'
    END

{% endmacro %}


{% macro provider_incentive_eligible(rating, total_encounters, appointment_acceptance_rate, incentive_type='standard') %}
{#
    Determines if a provider is eligible for incentive programs.

    Args:
        rating: Provider's average patient satisfaction rating
        total_encounters: Number of completed patient encounters
        appointment_acceptance_rate: Appointment acceptance rate (0-1)
        incentive_type: Type of incentive program ('standard', 'premium', 'bonus')

    Returns:
        Boolean indicating eligibility
#}

    CASE
        WHEN '{{ incentive_type }}' = 'premium' THEN
            -- Elite providers: high rating, extensive experience, high acceptance
            {{ rating }} >= 4.8 AND {{ total_encounters }} >= 100 AND {{ appointment_acceptance_rate }} >= 0.90
        WHEN '{{ incentive_type }}' = 'bonus' THEN
            -- Experienced providers with strong performance
            {{ rating }} >= 4.5 AND {{ total_encounters }} >= 50 AND {{ appointment_acceptance_rate }} >= 0.80
        ELSE  -- standard
            -- All providers meeting baseline quality thresholds
            {{ rating }} >= 4.0 AND {{ total_encounters }} >= 25 AND {{ appointment_acceptance_rate }} >= 0.70
    END

{% endmacro %}

