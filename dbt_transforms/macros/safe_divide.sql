{% macro safe_divide(numerator, denominator, default_value=0) %}
{#
    Safely divides two numbers, returning a default value when the denominator is zero or null.

    This macro prevents division by zero errors which are common in metrics calculations
    such as conversion rates, averages, and percentages.

    Args:
        numerator: The number to be divided (can be a column name or expression)
        denominator: The number to divide by (can be a column name or expression)
        default_value: The value to return when division is not possible (default: 0)

    Returns:
        The result of division, or the default_value if denominator is zero or null

    Examples:
        {{ safe_divide('total_revenue', 'encounter_count') }}
        -- Returns: CASE WHEN encounter_count IS NULL OR encounter_count = 0 THEN 0 ELSE total_revenue / encounter_count END

        {{ safe_divide('completed_encounters', 'total_encounters', 'NULL') }}
        -- Returns completion rate or NULL if no encounters

        {{ safe_divide('tips_amount', 'encounter_count', 0.00) }}
        -- Returns average tip or 0.00 if no encounters

    Usage in models:
        SELECT
            provider_id,
            {{ safe_divide('total_tips', 'completed_encounters') }} as avg_tip_per_encounter,
            {{ safe_divide('five_star_ratings', 'total_ratings') }} * 100 as five_star_pct
        FROM provider_metrics
#}

    CASE
        WHEN {{ denominator }} IS NULL OR {{ denominator }} = 0
        THEN {{ default_value }}
        ELSE CAST({{ numerator }} AS DOUBLE) / CAST({{ denominator }} AS DOUBLE)
    END

{% endmacro %}


{% macro safe_divide_pct(numerator, denominator, decimal_places=2) %}
{#
    Safely calculates a percentage from two numbers.

    Args:
        numerator: The number to be divided
        denominator: The number to divide by
        decimal_places: Number of decimal places to round to (default: 2)

    Returns:
        The percentage (0-100 scale), rounded to specified decimal places

    Example:
        {{ safe_divide_pct('converted_users', 'total_users') }}
        -- Returns conversion rate as percentage
#}

    ROUND(
        CASE
            WHEN {{ denominator }} IS NULL OR {{ denominator }} = 0
            THEN 0
            ELSE (CAST({{ numerator }} AS DOUBLE) / CAST({{ denominator }} AS DOUBLE)) * 100
        END,
        {{ decimal_places }}
    )

{% endmacro %}

