{% macro surrogate_key(field_list) %}
{#
    Generates a surrogate key (hash) from one or more fields.

    Surrogate keys are essential for:
    - Creating unique identifiers in dimensional models
    - Handling composite keys
    - Enabling slowly changing dimension tracking
    - Consistent key generation across environments

    This macro uses MD5 hashing to create deterministic keys.
    The same inputs will always produce the same key.

    Args:
        field_list: List of field names to include in the key

    Returns:
        MD5 hash string representing the surrogate key

    Notes:
        - NULL values are converted to '_NULL_' to ensure consistent hashing
        - Fields are separated by '||' (double pipe) to avoid collision
        - All values are cast to VARCHAR before hashing

    Examples:
        {{ surrogate_key(['patient_id']) }}
        -- Returns: MD5(COALESCE(CAST(patient_id AS VARCHAR), '_NULL_'))

        {{ surrogate_key(['encounter_id', 'item_id']) }}
        -- Returns composite key from multiple fields

        {{ surrogate_key(['facility_id', 'effective_date']) }}
        -- Returns key for SCD tracking

    Usage in models:
        SELECT
            {{ surrogate_key(['encounter_id']) }} as encounter_key,
            {{ surrogate_key(['patient_id', 'encounter_date']) }} as patient_daily_key,
            *
        FROM encounters
#}

    MD5(
        {%- for field in field_list %}
        COALESCE(CAST({{ field }} AS VARCHAR), '_NULL_')
        {%- if not loop.last %} || '||' || {% endif -%}
        {%- endfor %}
    )

{% endmacro %}


{% macro surrogate_key_bigint(field_list) %}
{#
    Generates a surrogate key as BIGINT for better join performance.

    Uses a hash function that returns an integer for faster joins
    and smaller storage than string-based keys.

    Args:
        field_list: List of field names to include in the key

    Returns:
        BIGINT hash value

    Note: Risk of collision is higher than MD5 but acceptable for most use cases.
#}

    ABS(HASH(
        {%- for field in field_list %}
        COALESCE(CAST({{ field }} AS VARCHAR), '_NULL_')
        {%- if not loop.last %} || '||' || {% endif -%}
        {%- endfor %}
    ))

{% endmacro %}


{% macro natural_key(field_list, separator='_') %}
{#
    Creates a readable natural key by concatenating fields.

    Unlike surrogate keys, natural keys are human-readable and
    can be useful for debugging and data exploration.

    Args:
        field_list: List of field names to concatenate
        separator: Character(s) to separate fields (default: '_')

    Returns:
        Concatenated string of field values

    Example:
        {{ natural_key(['facility_id', 'procedure_id']) }}
        -- Returns: 'REST_123_ITEM_456'
#}

    CONCAT_WS('{{ separator }}',
        {%- for field in field_list %}
        CAST({{ field }} AS VARCHAR)
        {%- if not loop.last %}, {% endif -%}
        {%- endfor %}
    )

{% endmacro %}


{% macro generate_uuid() %}
{#
    Generates a UUID (Universally Unique Identifier).

    Useful for generating unique identifiers for new records
    when natural keys are not available.

    Returns:
        UUID string

    Note: This creates a new UUID each time it's called,
    so it's not suitable for deterministic key generation.
#}

    UUID()

{% endmacro %}


{% macro scd_type2_key(entity_key, effective_date, expiration_date) %}
{#
    Generates a key for Slowly Changing Dimension Type 2 records.

    This key uniquely identifies a specific version of a dimension record.

    Args:
        entity_key: The business key of the entity
        effective_date: The date this version became effective
        expiration_date: The date this version expired (NULL if current)

    Returns:
        Unique key for this specific version of the record
#}

    {{ surrogate_key([entity_key, effective_date]) }}

{% endmacro %}


{% macro fact_key(dimension_keys, transaction_id=none) %}
{#
    Generates a fact table key from dimension keys and optional transaction ID.

    For transactional facts, includes the transaction ID.
    For periodic snapshot facts, uses only dimension keys.

    Args:
        dimension_keys: List of dimension key columns
        transaction_id: Optional transaction identifier

    Returns:
        Unique fact record key
#}

    {% if transaction_id %}
        {{ surrogate_key(dimension_keys + [transaction_id]) }}
    {% else %}
        {{ surrogate_key(dimension_keys) }}
    {% endif %}

{% endmacro %}


{% macro dedup_key(source_system, source_table, source_record_id) %}
{#
    Creates a deduplication key for records from multiple sources.

    Useful when integrating data from multiple systems where the same
    entity might have different IDs in each system.

    Args:
        source_system: Identifier for the source system
        source_table: Source table name
        source_record_id: Record ID in the source system

    Returns:
        Unique key across all source systems
#}

    {{ surrogate_key([source_system, source_table, source_record_id]) }}

{% endmacro %}

