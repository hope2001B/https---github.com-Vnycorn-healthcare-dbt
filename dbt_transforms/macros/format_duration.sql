{% macro format_duration(seconds) %}
{#
    Formats a duration in seconds to a human-readable string.

    This macro converts raw seconds into readable formats for:
    - encounter time displays
    - Wait time reporting
    - provider active time tracking
    - patient-facing time estimates

    Format outputs:
        - Under 1 minute: "45s"
        - Under 1 hour: "25m 30s"
        - Under 24 hours: "2h 15m"
        - Over 24 hours: "1d 5h 30m"

    Args:
        seconds: Duration in seconds (column name or expression)

    Returns:
        Formatted duration string

    Examples:
        {{ format_duration('wait_time_seconds') }}
        -- Returns '25m 30s' for 1530 seconds

        {{ format_duration('wait_time_seconds') }}
        -- Returns '5m 0s' for 300 seconds

    Usage in models:
        SELECT
            encounter_id,
            wait_time_seconds,
            {{ format_duration('wait_time_seconds') }} as wait_time_display,
            {{ format_duration('facility_prep_seconds') }} as intake_time_display
        FROM encounters
#}

    CASE
        WHEN {{ seconds }} IS NULL THEN NULL
        WHEN {{ seconds }} < 0 THEN 'Invalid'
        WHEN {{ seconds }} < 60 THEN
            CONCAT(CAST({{ seconds }} AS INTEGER), 's')
        WHEN {{ seconds }} < 3600 THEN
            CONCAT(
                CAST(FLOOR({{ seconds }} / 60) AS INTEGER), 'm ',
                CAST(CAST({{ seconds }} AS INTEGER) % 60 AS VARCHAR), 's'
            )
        WHEN {{ seconds }} < 86400 THEN
            CONCAT(
                CAST(FLOOR({{ seconds }} / 3600) AS INTEGER), 'h ',
                CAST(FLOOR((CAST({{ seconds }} AS INTEGER) % 3600) / 60) AS INTEGER), 'm'
            )
        ELSE
            CONCAT(
                CAST(FLOOR({{ seconds }} / 86400) AS INTEGER), 'd ',
                CAST(FLOOR((CAST({{ seconds }} AS INTEGER) % 86400) / 3600) AS INTEGER), 'h ',
                CAST(FLOOR((CAST({{ seconds }} AS INTEGER) % 3600) / 60) AS INTEGER), 'm'
            )
    END

{% endmacro %}


{% macro format_duration_short(seconds) %}
{#
    Formats duration in a compact format (e.g., "25:30" for 25 minutes 30 seconds).

    Args:
        seconds: Duration in seconds

    Returns:
        Compact formatted string (MM:SS or HH:MM:SS)
#}

    CASE
        WHEN {{ seconds }} IS NULL THEN NULL
        WHEN {{ seconds }} < 3600 THEN
            CONCAT(
                LPAD(CAST(FLOOR({{ seconds }} / 60) AS VARCHAR), 2, '0'), ':',
                LPAD(CAST(CAST({{ seconds }} AS INTEGER) % 60 AS VARCHAR), 2, '0')
            )
        ELSE
            CONCAT(
                LPAD(CAST(FLOOR({{ seconds }} / 3600) AS VARCHAR), 2, '0'), ':',
                LPAD(CAST(FLOOR((CAST({{ seconds }} AS INTEGER) % 3600) / 60) AS VARCHAR), 2, '0'), ':',
                LPAD(CAST(CAST({{ seconds }} AS INTEGER) % 60 AS VARCHAR), 2, '0')
            )
    END

{% endmacro %}


{% macro format_duration_minutes(seconds) %}
{#
    Formats duration showing only minutes (rounded).

    Args:
        seconds: Duration in seconds

    Returns:
        String like "25 min" or "1 hr 15 min"
#}

    CASE
        WHEN {{ seconds }} IS NULL THEN NULL
        WHEN {{ seconds }} < 60 THEN '< 1 min'
        WHEN {{ seconds }} < 3600 THEN
            CONCAT(CAST(ROUND({{ seconds }} / 60) AS INTEGER), ' min')
        ELSE
            CONCAT(
                CAST(FLOOR({{ seconds }} / 3600) AS INTEGER), ' hr ',
                CAST(ROUND((CAST({{ seconds }} AS INTEGER) % 3600) / 60) AS INTEGER), ' min'
            )
    END

{% endmacro %}


{% macro seconds_to_minutes(seconds, decimal_places=1) %}
{#
    Converts seconds to minutes as a decimal number.

    Args:
        seconds: Duration in seconds
        decimal_places: Number of decimal places (default: 1)

    Returns:
        Duration in minutes as decimal
#}

    ROUND(CAST({{ seconds }} AS DOUBLE) / 60.0, {{ decimal_places }})

{% endmacro %}


{% macro seconds_to_hours(seconds, decimal_places=2) %}
{#
    Converts seconds to hours as a decimal number.

    Args:
        seconds: Duration in seconds
        decimal_places: Number of decimal places (default: 2)

    Returns:
        Duration in hours as decimal
#}

    ROUND(CAST({{ seconds }} AS DOUBLE) / 3600.0, {{ decimal_places }})

{% endmacro %}


{% macro minutes_to_seconds(minutes) %}
{#
    Converts minutes to seconds.

    Args:
        minutes: Duration in minutes

    Returns:
        Duration in seconds
#}

    CAST({{ minutes }} * 60 AS INTEGER)

{% endmacro %}


{% macro hours_to_seconds(hours) %}
{#
    Converts hours to seconds.

    Args:
        hours: Duration in hours

    Returns:
        Duration in seconds
#}

    CAST({{ hours }} * 3600 AS INTEGER)

{% endmacro %}


{% macro duration_between(start_timestamp, end_timestamp, unit='seconds') %}
{#
    Calculates duration between two timestamps.

    Args:
        start_timestamp: Start time
        end_timestamp: End time
        unit: Output unit - 'seconds', 'minutes', 'hours' (default: 'seconds')

    Returns:
        Duration in specified unit
#}

    CASE
        WHEN {{ end_timestamp }} IS NULL OR {{ start_timestamp }} IS NULL THEN NULL
        {% if unit == 'minutes' %}
        ELSE EXTRACT(EPOCH FROM ({{ end_timestamp }} - {{ start_timestamp }})) / 60.0
        {% elif unit == 'hours' %}
        ELSE EXTRACT(EPOCH FROM ({{ end_timestamp }} - {{ start_timestamp }})) / 3600.0
        {% else %}
        ELSE EXTRACT(EPOCH FROM ({{ end_timestamp }} - {{ start_timestamp }}))
        {% endif %}
    END

{% endmacro %}


{% macro duration_category(minutes) %}
{#
    Categorizes a duration into buckets.

    Args:
        minutes: Duration in minutes

    Returns:
        Duration category string
#}

    CASE
        WHEN {{ minutes }} IS NULL THEN 'unknown'
        WHEN {{ minutes }} <= 5 THEN 'very_short'
        WHEN {{ minutes }} <= 15 THEN 'short'
        WHEN {{ minutes }} <= 30 THEN 'medium'
        WHEN {{ minutes }} <= 60 THEN 'long'
        ELSE 'very_long'
    END

{% endmacro %}


{% macro estimate_display_time(eta_minutes) %}
{#
    Formats ETA for patient display with appropriate rounding.

    patient-facing ETAs should be rounded up and shown in ranges
    to set appropriate expectations.

    Args:
        eta_minutes: Estimated time in minutes

    Returns:
        Display string like "20-30 min" or "45-55 min"
#}

    CASE
        WHEN {{ eta_minutes }} IS NULL THEN 'Calculating...'
        WHEN {{ eta_minutes }} <= 15 THEN '10-15 min'
        WHEN {{ eta_minutes }} <= 20 THEN '15-20 min'
        WHEN {{ eta_minutes }} <= 25 THEN '20-25 min'
        WHEN {{ eta_minutes }} <= 30 THEN '25-30 min'
        WHEN {{ eta_minutes }} <= 35 THEN '30-35 min'
        WHEN {{ eta_minutes }} <= 40 THEN '35-40 min'
        WHEN {{ eta_minutes }} <= 45 THEN '40-45 min'
        WHEN {{ eta_minutes }} <= 50 THEN '45-50 min'
        WHEN {{ eta_minutes }} <= 60 THEN '50-60 min'
        ELSE CONCAT(CAST(CEIL({{ eta_minutes }} / 10) * 10 - 10 AS INTEGER), '-',
                    CAST(CEIL({{ eta_minutes }} / 10) * 10 AS INTEGER), ' min')
    END

{% endmacro %}

