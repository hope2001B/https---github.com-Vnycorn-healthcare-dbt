{{
    config(
        materialized='view',
        tags=['claims', 'staging']
    )
}}

with source as (
    select * from {{ source('raw_claims', 'invoices') }}
),
renamed as (
    select
        invoice_id,
        invoice_uuid,
        invoice_number,
        customer_id          as patient_id,
        restaurant_id        as facility_id,
        driver_id            as provider_id,
        invoice_type,
        billing_period_start,
        billing_period_end,
        subtotal,
        tax_amount,
        discount_amount,
        total_amount,
        currency,
        status,
        due_date,
        paid_date,
        payment_id,
        notes,
        issued_at,
        created_at,
        updated_at
    from source
)

select * from renamed






