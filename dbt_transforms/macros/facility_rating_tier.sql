{% macro facility_rating_tier(rating) %}
{#
    Categorizes healthcare facility ratings into quality tiers.

    This macro classifies facilities (hospitals, clinics, labs, imaging centers)
    based on patient satisfaction ratings to support:
    - Facility discovery and ranking for patients
    - Quality-based network inclusion
    - Partner/network management
    - Featured facility selection for insurance networks

    Tiers:
        - 'premium': Top-tier facilities, featured network placement (>= premium_min)
        - 'excellent': High-quality partners, priority in patient search (>= excellent_min)
        - 'good': Solid performers, standard network listing (>= good_min)
        - 'average': Acceptable quality, monitoring needed (>= average_min)
        - 'below_average': Quality concerns, accreditation review required (< average_min)

    Args:
        rating: Facility patient satisfaction rating score (typically 1.0 to 5.0)

    Returns:
        Tier string indicating quality level

    Thresholds (from vars):
        - premium_min: 4.7 (default)
        - excellent_min: 4.5 (default)
        - good_min: 4.0 (default)
        - average_min: 3.5 (default)

    Examples:
        {{ facility_rating_tier('average_rating') }}
        -- Returns facility tier based on patient satisfaction rating

    Usage in models:
        SELECT
            facility_id,
            average_rating,
            {{ facility_rating_tier('average_rating') }} as quality_tier,
            CASE WHEN {{ facility_rating_tier('average_rating') }} = 'premium'
                 THEN true ELSE false END as featured_network_eligible
        FROM facility_metrics
#}

    {%- set thresholds = var('facility_rating_thresholds', {}) -%}
    {%- set premium_min = thresholds.get('premium_min', 4.7) -%}
    {%- set excellent_min = thresholds.get('excellent_min', 4.5) -%}
    {%- set good_min = thresholds.get('good_min', 4.0) -%}
    {%- set average_min = thresholds.get('average_min', 3.5) -%}

    CASE
        WHEN {{ rating }} IS NULL THEN 'unrated'
        WHEN {{ rating }} >= {{ premium_min }} THEN 'premium'
        WHEN {{ rating }} >= {{ excellent_min }} THEN 'excellent'
        WHEN {{ rating }} >= {{ good_min }} THEN 'good'
        WHEN {{ rating }} >= {{ average_min }} THEN 'average'
        ELSE 'below_average'
    END

{% endmacro %}


{% macro facility_quality_score(rating, encounter_accuracy_rate, intake_time_score, total_encounters, min_encounters=100) %}
{#
    Calculates a comprehensive facility quality score.

    Combines multiple clinical and operational quality metrics
    into a single score for network ranking and benchmarking.

    Args:
        rating: Patient satisfaction rating (1-5)
        encounter_accuracy_rate: Percentage of encounters without clinical errors (0-1)
        intake_time_score: Score for meeting patient intake time targets (0-100)
        total_encounters: Number of encounters processed
        min_encounters: Minimum encounters for full confidence (default: 100)

    Returns:
        Quality score from 0 to 100
#}

    CASE
        WHEN {{ total_encounters }} < 10 THEN NULL  -- Insufficient data
        ELSE
            -- Weight components: 40% patient satisfaction, 30% clinical accuracy, 30% intake time
            (
                ({{ rating }} / 5.0 * 40) +
                ({{ encounter_accuracy_rate }} * 30) +
                ({{ intake_time_score }} / 100 * 30)
            ) *
            -- Confidence multiplier based on encounter volume
            LEAST(1.0, {{ total_encounters }}::FLOAT / {{ min_encounters }})
    END

{% endmacro %}


{% macro facility_health_status(rating, encounter_accuracy_rate, avg_intake_time_minutes, cancellation_rate) %}
{#
    Determines facility operational health status.

    Used for identifying facilities that need network management attention,
    accreditation review, or quality improvement intervention.

    Args:
        rating: Current average patient satisfaction rating
        encounter_accuracy_rate: Clinical encounter accuracy percentage (0-1)
        avg_intake_time_minutes: Average patient intake/registration time
        cancellation_rate: Appointment cancellation rate (0-1)

    Returns:
        Health status: 'healthy', 'attention_needed', 'at_risk', 'critical'
#}

    CASE
        WHEN {{ rating }} >= 4.5 AND {{ encounter_accuracy_rate }} >= 0.95
             AND {{ avg_intake_time_minutes }} <= 15 AND {{ cancellation_rate }} <= 0.02
        THEN 'healthy'
        WHEN {{ rating }} >= 4.0 AND {{ encounter_accuracy_rate }} >= 0.90
             AND {{ avg_intake_time_minutes }} <= 30 AND {{ cancellation_rate }} <= 0.05
        THEN 'attention_needed'
        WHEN {{ rating }} >= 3.5 AND {{ encounter_accuracy_rate }} >= 0.85
             AND {{ cancellation_rate }} <= 0.10
        THEN 'at_risk'
        ELSE 'critical'
    END

{% endmacro %}


{% macro facility_tier_benefits(tier) %}
{#
    Returns the reimbursement rate and network benefits for a facility tier.

    Used in financial models to calculate facility reimbursement rates
    and determine network inclusion benefits.

    Args:
        tier: Facility quality tier

    Returns:
        Reimbursement rate (decimal)
#}

    CASE
        WHEN {{ tier }} = 'premium'      THEN 0.92  -- 92% reimbursement, featured network placement
        WHEN {{ tier }} = 'excellent'    THEN 0.88  -- 88% reimbursement, priority patient referrals
        WHEN {{ tier }} = 'good'         THEN 0.82  -- 82% reimbursement, standard network listing
        WHEN {{ tier }} = 'average'      THEN 0.76  -- 76% reimbursement, monitored status
        ELSE 0.70  -- 70% reimbursement, quality improvement plan required
    END

{% endmacro %}


{% macro facility_search_boost(tier, is_in_network, distance_km) %}
{#
    Calculates search ranking boost for facility discovery.

    Used to rank facilities in patient-facing portals and
    insurance network directories based on quality and proximity.

    Args:
        tier: Facility quality tier
        is_in_network: Whether facility is in the patient's insurance network
        distance_km: Distance from patient location

    Returns:
        Boost score for search ranking algorithm
#}

    (
        -- Base tier score
        CASE
            WHEN {{ tier }} = 'premium'      THEN 100
            WHEN {{ tier }} = 'excellent'    THEN 80
            WHEN {{ tier }} = 'good'         THEN 60
            WHEN {{ tier }} = 'average'      THEN 40
            ELSE 20
        END
        -- In-network boost (patients prefer in-network facilities)
        + CASE WHEN {{ is_in_network }} THEN 30 ELSE 0 END
        -- Distance penalty (closer = better for patients)
        - ({{ distance_km }} * 5)
    )

{% endmacro %}

