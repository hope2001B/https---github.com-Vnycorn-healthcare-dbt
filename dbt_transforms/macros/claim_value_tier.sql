{% macro claim_value_tier(claim_value) %}
{#
    Categorizes healthcare claims by their monetary value into tiers.

    This macro classifies claims based on total value to support:
    - Revenue cycle analysis and segmentation
    - Claims prioritization and adjudication workflow
    - Insurance plan targeting and analysis
    - Unit economics and reimbursement analysis

    Tiers:
        - 'premium': High-value claims, priority adjudication (>= premium_min)
        - 'high': Above-average claims (>= high_min)
        - 'medium': Standard claims (>= medium_min)
        - 'low': Below-average claims (>= low_min)
        - 'small': Minimal procedure claims (< low_min)

    Args:
        claim_value: Claim total in dollars (column name or expression)

    Returns:
        Tier string indicating claim value category

    Thresholds (from vars):
        - premium_min: $5000.00 (default)
        - high_min: $1000.00 (default)
        - medium_min: $500.00 (default)
        - low_min: $100.00 (default)

    Examples:
        {{ claim_value_tier('claim_total') }}
        -- Returns claim value tier

    Usage in models:
        SELECT
            claim_id,
            claim_total,
            {{ claim_value_tier('claim_total') }} as value_tier,
            CASE WHEN {{ claim_value_tier('claim_total') }} IN ('premium', 'high')
                 THEN true ELSE false END as priority_adjudication
        FROM claims
#}

    {%- set tiers = var('claim_value_tiers', {}) -%}
    {%- set premium_min = tiers.get('premium_min', 5000.00) -%}
    {%- set high_min = tiers.get('high_min', 1000.00) -%}
    {%- set medium_min = tiers.get('medium_min', 500.00) -%}
    {%- set low_min = tiers.get('low_min', 100.00) -%}

    CASE
        WHEN {{ claim_value }} IS NULL THEN 'unknown'
        WHEN {{ claim_value }} >= {{ premium_min }} THEN 'premium'
        WHEN {{ claim_value }} >= {{ high_min }} THEN 'high'
        WHEN {{ claim_value }} >= {{ medium_min }} THEN 'medium'
        WHEN {{ claim_value }} >= {{ low_min }} THEN 'low'
        ELSE 'small'
    END

{% endmacro %}


{% macro claim_profitability_tier(gross_margin_pct) %}
{#
    Categorizes claims/encounters by profitability margin.
    Useful for identifying high-margin service lines and procedures.

    Args:
        gross_margin_pct: Gross margin percentage (0-100)

    Returns:
        Profitability tier: 'highly_profitable', 'profitable', 'marginal', 'break_even', 'unprofitable'
#}

    CASE
        WHEN {{ gross_margin_pct }} IS NULL THEN 'unknown'
        WHEN {{ gross_margin_pct }} >= 30 THEN 'highly_profitable'
        WHEN {{ gross_margin_pct }} >= 20 THEN 'profitable'
        WHEN {{ gross_margin_pct }} >= 10 THEN 'marginal'
        WHEN {{ gross_margin_pct }} >= 0  THEN 'break_even'
        ELSE 'unprofitable'
    END

{% endmacro %}


{% macro calculate_claim_margin(claim_subtotal, facility_fee, admin_fee, provider_reimbursement_pct, care_coordinator_payout, insurance_adjustment) %}
{#
    Calculates the gross margin for a healthcare claim/encounter.

    Revenue components:
        - Provider reimbursement (% of claim subtotal from insurer)
        - Facility fee (charged to patient/insurer)
        - Administrative fee (processing and documentation)

    Cost components:
        - Care coordinator payout
        - Insurance adjustment/write-off (contractual discount)

    Args:
        claim_subtotal: Procedure/service subtotal before fees
        facility_fee: Facility usage fee charged
        admin_fee: Administrative/processing fee charged
        provider_reimbursement_pct: Reimbursement percentage (e.g., 0.80 for 80%)
        care_coordinator_payout: Amount paid to care coordinator
        insurance_adjustment: Contractual insurance adjustment/write-off amount

    Returns:
        Gross margin in dollars
#}

    (
        -- Revenue
        ({{ claim_subtotal }} * {{ provider_reimbursement_pct }}) +  -- Provider reimbursement
        {{ facility_fee }} +                                          -- Facility fee
        {{ admin_fee }}                                               -- Administrative fee
        -- Costs
        - {{ care_coordinator_payout }}                               -- Care coordinator payout
        - COALESCE({{ insurance_adjustment }}, 0)                     -- Contractual adjustment/write-off
    )

{% endmacro %}


{% macro claim_procedure_count_category(procedure_count) %}
{#
    Categorizes encounters by number of procedures/line items billed.
    Useful for identifying complex vs routine encounters.

    Args:
        procedure_count: Number of procedures/services in the claim

    Returns:
        Procedure count category
#}

    CASE
        WHEN {{ procedure_count }} IS NULL THEN 'unknown'
        WHEN {{ procedure_count }} = 1      THEN 'single_procedure'
        WHEN {{ procedure_count }} <= 3     THEN 'simple_encounter'
        WHEN {{ procedure_count }} <= 6     THEN 'moderate_encounter'
        WHEN {{ procedure_count }} <= 10    THEN 'complex_encounter'
        ELSE 'high_complexity'
    END

{% endmacro %}


{% macro is_high_value_claim(claim_value, procedure_count) %}
{#
    Determines if a claim qualifies as high-value based on multiple factors.

    High-value claims get priority adjudication and dedicated billing support.

    Args:
        claim_value: Total claim value in dollars
        procedure_count: Number of procedures/services billed

    Returns:
        Boolean indicating high-value claim status
#}

    {%- set premium_min = var('claim_value_tiers', {}).get('premium_min', 5000.00) -%}

    (
        {{ claim_value }} >= {{ premium_min }}
        OR ({{ claim_value }} >= 1000 AND {{ procedure_count }} >= 5)
    )

{% endmacro %}


{% macro claim_fee_breakdown(claim_subtotal, distance_km, is_emergency, has_insurance) %}
{#
    Calculates standard fee breakdown for a healthcare claim/encounter.
    Used for billing analysis and patient cost communication.

    Returns a struct with:
        - facility_fee
        - admin_fee
        - uninsured_surcharge
        - total_fees
#}

    STRUCT(
        -- Facility fee: base + complexity component
        CASE
            WHEN {{ has_insurance }} THEN
                CASE
                    WHEN {{ distance_km }} <= 5  THEN 50.00
                    WHEN {{ distance_km }} <= 15 THEN 75.00
                    WHEN {{ distance_km }} <= 30 THEN 100.00
                    ELSE 150.00 + ({{ distance_km }} - 30) * 2.00
                END
            ELSE  -- Self-pay / uninsured
                CASE
                    WHEN {{ distance_km }} <= 5  THEN 75.00
                    WHEN {{ distance_km }} <= 15 THEN 110.00
                    WHEN {{ distance_km }} <= 30 THEN 150.00
                    ELSE 200.00 + ({{ distance_km }} - 30) * 2.50
                END
        END *
        CASE WHEN {{ is_emergency }} THEN 1.50 ELSE 1.0 END  -- Emergency surcharge
        AS facility_fee,

        -- Admin fee: percentage of claim subtotal
        {{ claim_subtotal }} * 0.05 AS admin_fee,

        -- Uninsured surcharge
        CASE WHEN NOT {{ has_insurance }} THEN 25.00 ELSE 0.00 END AS uninsured_surcharge
    )

{% endmacro %}

