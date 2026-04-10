{% macro patient_lifetime_value(avg_claim_value, encounters_per_month, gross_margin_pct, lifespan_months=null, discount_rate=null) %}
{#
    Calculates Patient Lifetime Value (PLV) using the standard formula.

    PLV is a critical metric for:
    - Patient acquisition cost (PAC) analysis
    - Healthcare marketing budget allocation
    - Patient segmentation by care needs
    - Retention and care management investment decisions

    Formula:
        PLV = (Average Claim Value * Encounters per Month * Gross Margin %) * Lifespan

    For discounted PLV (NPV):
        PLV = Monthly Value * (1 - (1 + r)^-n) / r
        Where r = discount rate, n = lifespan in months

    Args:
        avg_claim_value: Average claim/encounter value in dollars
        encounters_per_month: Average number of encounters (visits) per month
        gross_margin_pct: Gross margin percentage (as decimal, e.g., 0.25 for 25%)
        lifespan_months: Expected patient relationship lifespan (default from vars)
        discount_rate: Annual discount rate for NPV (default from vars)

    Returns:
        Patient lifetime value in dollars

    Examples:
        {{ patient_lifetime_value('avg_claim_value', 'encounters_per_month', 0.25) }}
        -- Returns simple PLV

        {{ patient_lifetime_value('avg_claim_value', 'monthly_encounters', 'margin_pct', 24, 0.10) }}
        -- Returns PLV with custom lifespan and discount rate

    Usage in models:
        SELECT
            patient_id,
            {{ patient_lifetime_value('avg_claim_value', 'encounters_per_month', 0.25) }} as plv,
            {{ patient_lifetime_value_discounted('avg_claim_value', 'encounters_per_month', 0.25) }} as plv_npv
        FROM patient_metrics
#}

    {%- set plv_params = var('plv_parameters', {}) -%}
    {%- set default_lifespan = plv_params.get('average_patient_lifespan_months', 24) -%}
    {%- set default_discount = plv_params.get('discount_rate', 0.10) -%}

    {%- set actual_lifespan = lifespan_months if lifespan_months is not none else default_lifespan -%}

    (
        {{ avg_claim_value }} * {{ encounters_per_month }} * {{ gross_margin_pct }} * {{ actual_lifespan }}
    )

{% endmacro %}


{% macro patient_lifetime_value_discounted(avg_claim_value, encounters_per_month, gross_margin_pct, lifespan_months=null, discount_rate=null) %}
{#
    Calculates discounted Patient Lifetime Value (Net Present Value of future cash flows).

    Provides a more accurate PLV by accounting for the time value of money.
    Useful for long-term chronic care patient projections.

    Formula:
        Monthly Value = Avg Claim Value * Encounters/Month * Margin
        PLV = Monthly Value * ((1 - (1 + monthly_rate)^-months) / monthly_rate)

    Args:
        avg_claim_value: Average claim/encounter value
        encounters_per_month: Encounters per month
        gross_margin_pct: Gross margin (decimal)
        lifespan_months: Patient relationship lifespan
        discount_rate: Annual discount rate

    Returns:
        Discounted patient lifetime value
#}

    {%- set plv_params = var('plv_parameters', {}) -%}
    {%- set default_lifespan = plv_params.get('average_patient_lifespan_months', 24) -%}
    {%- set default_discount = plv_params.get('discount_rate', 0.10) -%}

    {%- set actual_lifespan = lifespan_months if lifespan_months is not none else default_lifespan -%}
    {%- set actual_discount = discount_rate if discount_rate is not none else default_discount -%}

    (
        {{ avg_claim_value }} * {{ encounters_per_month }} * {{ gross_margin_pct }} *
        (
            (1 - POWER(1 + ({{ actual_discount }} / 12), -{{ actual_lifespan }})) /
            ({{ actual_discount }} / 12)
        )
    )

{% endmacro %}


{% macro patient_engagement_segment(total_encounters, total_claims, days_since_last_visit) %}
{#
    Segments patients based on their engagement and care utilization.

    Segments:
        - 'high_utilizer':    Frequent visits, high claims, recently active
        - 'chronic_managed':  Consistent care for ongoing conditions
        - 'preventive':       Shows proactive care-seeking behavior
        - 'lapsing':          Previously active, declining engagement (care gap risk)
        - 'inactive':         No recent visits (readmission/dropout risk)
        - 'new_patient':      Limited visit history

    Args:
        total_encounters: Total number of visits/encounters
        total_claims: Total claim amount billed
        days_since_last_visit: Days since most recent encounter

    Returns:
        Patient engagement segment string
#}

    {%- set segments = var('patient_engagement_segments', {}) -%}
    {%- set high_encounter_count = segments.get('high_utilizer_encounter_count', 20) -%}
    {%- set high_claims = segments.get('high_utilizer_total_claims', 5000.00) -%}
    {%- set medium_encounter_count = segments.get('medium_utilizer_encounter_count', 10) -%}
    {%- set medium_claims = segments.get('medium_utilizer_total_claims', 2000.00) -%}
    {%- set inactive_days = segments.get('inactive_days_threshold', 90) -%}
    {%- set lapsing_days = segments.get('lapsing_days_threshold', 45) -%}

    CASE
        -- High Utilizer: Frequent visits, high claims, recently active
        WHEN {{ total_encounters }} >= {{ high_encounter_count }}
             AND {{ total_claims }} >= {{ high_claims }}
             AND {{ days_since_last_visit }} <= 14
        THEN 'high_utilizer'

        -- Chronic Managed: Regular visits for ongoing care
        WHEN {{ total_encounters }} >= {{ medium_encounter_count }}
             AND {{ total_claims }} >= {{ medium_claims }}
             AND {{ days_since_last_visit }} <= 30
        THEN 'chronic_managed'

        -- Lapsing: Previously active, now showing care gap
        WHEN {{ total_encounters }} >= {{ medium_encounter_count }}
             AND {{ days_since_last_visit }} BETWEEN {{ lapsing_days }} AND {{ inactive_days }}
        THEN 'lapsing'

        -- Inactive: No recent visits (dropout/readmission risk)
        WHEN {{ days_since_last_visit }} > {{ inactive_days }}
        THEN 'inactive'

        -- Preventive: Some visits, recently engaged
        WHEN {{ total_encounters }} >= 3 AND {{ days_since_last_visit }} <= 30
        THEN 'preventive'

        -- New Patient: Limited history
        WHEN {{ total_encounters }} < 3
        THEN 'new_patient'

        ELSE 'occasional'
    END

{% endmacro %}


{% macro patient_rfm_score(recency_days, frequency_encounters, monetary_claims) %}
{#
    Calculates RFM (Recency, Frequency, Monetary) score for patient segmentation.

    In healthcare context:
        - Recency   = Days since last visit (lower = better engagement)
        - Frequency = Total encounters (higher = more care utilization)
        - Monetary  = Total claims value (higher = more complex/costly care)

    Each dimension scored 1-5 (5 = highest engagement/value).
    Combined score range: 3-15

    Args:
        recency_days: Days since last encounter (lower is better)
        frequency_encounters: Total number of encounters (higher is better)
        monetary_claims: Total claims value (higher is better)

    Returns:
        Combined RFM score (3-15, where 15 = most engaged/high-value patient)
#}

    (
        -- Recency score (5 = most recent visit)
        CASE
            WHEN {{ recency_days }} <= 7  THEN 5
            WHEN {{ recency_days }} <= 14 THEN 4
            WHEN {{ recency_days }} <= 30 THEN 3
            WHEN {{ recency_days }} <= 60 THEN 2
            ELSE 1
        END +
        -- Frequency score (5 = highest encounter count)
        CASE
            WHEN {{ frequency_encounters }} >= 20 THEN 5
            WHEN {{ frequency_encounters }} >= 10 THEN 4
            WHEN {{ frequency_encounters }} >= 5  THEN 3
            WHEN {{ frequency_encounters }} >= 2  THEN 2
            ELSE 1
        END +
        -- Monetary score (5 = highest claims value)
        CASE
            WHEN {{ monetary_claims }} >= 5000 THEN 5
            WHEN {{ monetary_claims }} >= 2500 THEN 4
            WHEN {{ monetary_claims }} >= 1000 THEN 3
            WHEN {{ monetary_claims }} >= 500  THEN 2
            ELSE 1
        END
    )

{% endmacro %}


{% macro plv_to_pac_ratio(plv, pac) %}
{#
    Calculates the PLV:PAC (Patient Lifetime Value to Patient Acquisition Cost) ratio.
    Healthcare equivalent of the LTV:pac ratio.

    Interpretation:
        - < 1: Losing money on patient acquisition/outreach
        - 1-3: Acceptable but room to improve care retention
        - 3-5: Healthy patient acquisition efficiency
        - > 5: May be under-investing in outreach or new patient programs

    Args:
        plv: Patient lifetime value
        pac: Patient acquisition cost (marketing, outreach, referral costs)

    Returns:
        PLV:PAC ratio
#}

    {{ safe_divide(plv, pac, 0) }}

{% endmacro %}


{% macro months_to_recover_pac(plv, pac, lifespan_months=24) %}
{#
    Calculates how many months it takes to recover patient acquisition cost.
    Also known as "PAC Payback Period" — useful for outreach ROI analysis.

    Args:
        plv: Patient lifetime value
        pac: Patient acquisition cost
        lifespan_months: Expected patient relationship lifespan in months

    Returns:
        Months to recover PAC
#}

    CASE
        WHEN {{ plv }} <= 0 THEN NULL
        ELSE {{ pac }} / ({{ plv }} / {{ lifespan_months }})
    END

{% endmacro %}
