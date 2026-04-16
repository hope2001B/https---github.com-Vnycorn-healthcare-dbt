

with source as (
    select * from "healthcare"."RAW_CUSTOMER"."customer_addresses_hist"
),
renamed as (
    select
        history_id,
        address_id,
        customer_id          as patient_id,
        address_type,
        street_address,
        city,
        state,
        postal_code,
        change_type,
        changed_fields,
        valid_from,
        valid_to,
        created_at
    from source
)

select * from renamed