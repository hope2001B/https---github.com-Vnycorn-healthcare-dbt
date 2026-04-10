{% macro appointment_urgency_category(wait_minutes) %}
{#
    Categorizes appointment wait times into performance buckets.

    This macro classifies wait times to help analyze care access performance,
    identify SLA compliance, and track operational efficiency across facilities.

    Categories:
        - 'immediate': Exceptional access speed (under immediate_max)
        - 'routine': Within expected timeframe (immediate_max to routine_max)
        - 'delayed': Acceptable but needs monitoring (routine_max to delayed_max)
        - 'critical_wait': SLA breach, requires investigation (above delayed_max)

    Args:
        wait_minutes: Actual appointment wait time in minutes (column name or expression)

    Returns:
        Category string: 'immediate', 'routine', 'delayed', or 'critical_wait'

    Thresholds (from vars):
        - immediate_max: 15 minutes (default)
        - routine_max: 30 minutes (default)
        - delayed_max: 60 minutes (default)

    Examples:
        {{ appointment_urgency_category('actual_wait_minutes') }}
        -- Returns: CASE WHEN actual_wait_minutes <= 15 THEN 'immediate' ...

    Usage in models:
        SELECT
            appointment_id,
            actual_wait_minutes,
            {{ appointment_urgency_category('actual_wait_minutes') }} as wait_performance,
            {{ appointment_urgency_category('actual_wait_minutes') }} = 'critical_wait' as is_sla_breach
        FROM encounters
#}

    {%- set thresholds = var('appointment_wait_thresholds', {}) -%}
    {%- set immediate_max = thresholds.get('immediate_max', 15) -%}
    {%- set routine_max = thresholds.get('routine_max', 30) -%}
    {%- set delayed_max = thresholds.get('delayed_max', 60) -%}

    CASE
        WHEN {{ wait_minutes }} IS NULL THEN 'unknown'
        WHEN {{ wait_minutes }} <= {{ immediate_max }} THEN 'immediate'
        WHEN {{ wait_minutes }} <= {{ routine_max }} THEN 'routine'
        WHEN {{ wait_minutes }} <= {{ delayed_max }} THEN 'delayed'
        ELSE 'critical_wait'
    END

{% endmacro %}


{% macro appointment_wait_score(wait_minutes, target_minutes=30) %}
{#
    Calculates an appointment wait time performance score (0-100).

    Score interpretation:
        - 100: Patient seen at or under half the target wait time
        - 75+: Excellent access performance
        - 50: Met target wait time exactly
        - 25-50: Slower than target but acceptable
        - 0-25: Significantly over target wait time

    Args:
        wait_minutes: Actual wait time in minutes
        target_minutes: Target wait time (default: 30)

    Returns:
        Score from 0 to 100
#}

    GREATEST(
        0,
        LEAST(
            100,
            CASE
                WHEN {{ wait_minutes }} <= {{ target_minutes }} / 2 THEN 100
                WHEN {{ wait_minutes }} <= {{ target_minutes }} THEN
                    50 + (50 * ({{ target_minutes }} - {{ wait_minutes }}) / ({{ target_minutes }} / 2))
                ELSE
                    50 * (1 - LEAST(1, ({{ wait_minutes }} - {{ target_minutes }}) / {{ target_minutes }}))
            END
        )
    )

{% endmacro %}


{% macro is_on_time_appointment(actual_minutes, scheduled_minutes, buffer_minutes=10) %}
{#
    Determines if a patient was seen on time (within scheduled time + buffer).

    Args:
        actual_minutes: Actual wait time before being seen
        scheduled_minutes: Scheduled/promised wait time
        buffer_minutes: Grace period buffer (default: 10 minutes)

    Returns:
        Boolean (true if on time, false if delayed)
#}

    ({{ actual_minutes }} <= {{ scheduled_minutes }} + {{ buffer_minutes }})

{% endmacro %}


{% macro appointment_delay_minutes(actual_minutes, scheduled_minutes) %}
{#
    Calculates how many minutes an appointment was delayed (or early).

    Returns:
        Positive number = minutes late (patient waited longer than scheduled)
        Negative number = minutes early (patient seen ahead of schedule)
        Zero = exactly on time
#}

    ({{ actual_minutes }} - {{ scheduled_minutes }})

{% endmacro %}


{% macro wait_time_bucket(wait_minutes, bucket_size=5) %}
{#
    Groups wait times into buckets for histogram analysis.
    Useful for understanding wait time distributions across facilities or providers.

    Args:
        wait_minutes: Wait time in minutes
        bucket_size: Size of each bucket in minutes (default: 5)

    Returns:
        String representing the bucket (e.g., '10-15', '15-20')
#}

    CONCAT(
        CAST(FLOOR({{ wait_minutes }} / {{ bucket_size }}) * {{ bucket_size }} AS VARCHAR),
        '-',
        CAST((FLOOR({{ wait_minutes }} / {{ bucket_size }}) + 1) * {{ bucket_size }} AS VARCHAR)
    )

{% endmacro %}

