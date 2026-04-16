{{
    config(
        materialized='view',
        tags=['claims', 'staging']
    )
}}

with source as (
    select * from {{ source('raw_claims', 'claim_methods') }}
),
renamed as (
    select
        payment_method_id,
        customer_id          as patient_id,
        method_type_id,
        provider_id,
        external_token,
        card_last_four,
        card_brand,
        card_exp_month,
        card_exp_year,
        billing_name,
        billing_address_line1,
        billing_address_line2,
        billing_city,
        billing_state,
        billing_postal_code,
        billing_country,
        is_default,
        is_verified,
        verification_date,
        is_active,
        created_at,
        updated_at,
        deleted_at
    from source
)

select * from renamed






