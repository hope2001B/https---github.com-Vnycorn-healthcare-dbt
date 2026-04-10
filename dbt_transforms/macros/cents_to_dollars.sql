{% macro cents_to_dollars(amount_cents, decimal_places=2) %}
{#
    Converts an amount from cents to dollars.

    Many payment systems and databases store monetary values in cents (integers)
    to avoid floating-point precision issues. This macro safely converts
    cents to dollars for display and reporting purposes.

    Args:
        amount_cents: Amount in cents (column name or expression)
        decimal_places: Number of decimal places to round to (default: 2)

    Returns:
        Amount in dollars, rounded to specified decimal places

    Examples:
        {{ cents_to_dollars('encounter_total_cents') }}
        -- Converts 1599 cents to $15.99

        {{ cents_to_dollars('copay_amount_cents', 2) }}
        -- Converts tip amount with 2 decimal places

    Usage in models:
        SELECT
            encounter_id,
            {{ cents_to_dollars('subtotal_cents') }} as subtotal,
            {{ cents_to_dollars('tax_cents') }} as tax,
            {{ cents_to_dollars('tip_cents') }} as tip,
            {{ cents_to_dollars('total_cents') }} as total
        FROM encounters
#}

    ROUND(CAST({{ amount_cents }} AS DOUBLE) / 100.0, {{ decimal_places }})

{% endmacro %}


{% macro dollars_to_cents(amount_dollars) %}
{#
    Converts an amount from dollars to cents.

    Useful when inserting or comparing against cent-based storage.

    Args:
        amount_dollars: Amount in dollars

    Returns:
        Amount in cents as integer

    Example:
        {{ dollars_to_cents('25.99') }}
        -- Returns 2599
#}

    CAST(ROUND({{ amount_dollars }} * 100) AS BIGINT)

{% endmacro %}


{% macro format_currency(amount, currency_code='USD', include_symbol=true) %}
{#
    Formats an amount as a currency string.

    Args:
        amount: Amount in dollars (or base currency unit)
        currency_code: ISO currency code (default: 'USD')
        include_symbol: Whether to include currency symbol (default: true)

    Returns:
        Formatted currency string

    Examples:
        {{ format_currency('encounter_total') }}
        -- Returns '$15.99'

        {{ format_currency('revenue', 'EUR', true) }}
        -- Returns formatted Euro amount
#}

    CASE
        WHEN {{ amount }} IS NULL THEN NULL
        {% if include_symbol %}
        WHEN '{{ currency_code }}' = 'USD' THEN CONCAT('$', FORMAT('{:,.2f}', {{ amount }}))
        WHEN '{{ currency_code }}' = 'EUR' THEN CONCAT(FORMAT('{:,.2f}', {{ amount }}), ' EUR')
        WHEN '{{ currency_code }}' = 'GBP' THEN CONCAT('GBP ', FORMAT('{:,.2f}', {{ amount }}))
        WHEN '{{ currency_code }}' = 'CAD' THEN CONCAT('C$', FORMAT('{:,.2f}', {{ amount }}))
        WHEN '{{ currency_code }}' = 'AUD' THEN CONCAT('A$', FORMAT('{:,.2f}', {{ amount }}))
        {% endif %}
        ELSE CONCAT(FORMAT('{:,.2f}', {{ amount }}), ' {{ currency_code }}')
    END

{% endmacro %}


{% macro apply_exchange_rate(amount, from_currency, to_currency, exchange_rate) %}
{#
    Converts an amount from one currency to another using an exchange rate.

    Args:
        amount: Amount in source currency
        from_currency: Source currency code
        to_currency: Target currency code
        exchange_rate: Exchange rate (amount in to_currency per 1 unit of from_currency)

    Returns:
        Converted amount in target currency

    Example:
        {{ apply_exchange_rate('revenue_eur', 'EUR', 'USD', 'eur_usd_rate') }}
#}

    ROUND({{ amount }} * {{ exchange_rate }}, 2)

{% endmacro %}


{% macro calculate_tax(subtotal, tax_rate) %}
{#
    Calculates tax amount from subtotal and tax rate.

    Args:
        subtotal: Pre-tax amount
        tax_rate: Tax rate as decimal (e.g., 0.0875 for 8.75%)

    Returns:
        Tax amount rounded to 2 decimal places
#}

    ROUND({{ subtotal }} * {{ tax_rate }}, 2)

{% endmacro %}


{% macro calculate_tip_percentage(copay_amount, subtotal) %}
{#
    Calculates tip as a percentage of the subtotal.

    Args:
        copay_amount: Tip amount in dollars
        subtotal: encounter subtotal

    Returns:
        Tip percentage (e.g., 20 for 20%)
#}

    CASE
        WHEN {{ subtotal }} IS NULL OR {{ subtotal }} = 0 THEN 0
        ELSE ROUND(({{ copay_amount }} / {{ subtotal }}) * 100, 1)
    END

{% endmacro %}


{% macro tip_tier(tip_percentage) %}
{#
    Categorizes tips into tiers for analysis.

    Args:
        tip_percentage: Tip as percentage (0-100 scale)

    Returns:
        Tip tier category
#}

    CASE
        WHEN {{ tip_percentage }} IS NULL OR {{ tip_percentage }} = 0 THEN 'no_tip'
        WHEN {{ tip_percentage }} < 10 THEN 'low'
        WHEN {{ tip_percentage }} < 15 THEN 'standard'
        WHEN {{ tip_percentage }} < 20 THEN 'good'
        WHEN {{ tip_percentage }} < 25 THEN 'generous'
        ELSE 'exceptional'
    END

{% endmacro %}


{% macro round_to_nearest(amount, nearest=0.05) %}
{#
    Rounds an amount to the nearest increment (useful for cash handling).

    Args:
        amount: Amount to round
        nearest: Increment to round to (default: 0.05 for nickel rounding)

    Returns:
        Rounded amount

    Example:
        {{ round_to_nearest('cash_amount', 0.25) }}
        -- Rounds to nearest quarter
#}

    ROUND({{ amount }} / {{ nearest }}) * {{ nearest }}

{% endmacro %}


{% macro sum_currency_safe(amount_column) %}
{#
    Sums a currency column with NULL handling.

    Args:
        amount_column: Column to sum

    Returns:
        Sum with COALESCE for NULL handling
#}

    COALESCE(SUM({{ amount_column }}), 0)

{% endmacro %}

