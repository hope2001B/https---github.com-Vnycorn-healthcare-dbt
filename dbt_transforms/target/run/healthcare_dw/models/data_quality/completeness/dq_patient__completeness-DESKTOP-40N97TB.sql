
  
  create view "food_delivery"."dev"."dq_patient__completeness__dbt_tmp" as (
    

-- Data quality check: patient completeness
-- Flags patients with missing critical fields

with patients as (
    select * from "food_delivery"."dev_staging"."stg_patient__patients"
),

dq_checks as (
    select
        customer_id,

        -- Completeness checks
        case when first_name is null then true else false end as missing_first_name,
        case when last_name is null then true else false end as missing_last_name,
        case when date_of_birth is null then true else false end as missing_dob,
        case when email is null then true else false end as missing_email,
        case when phone is null then true else false end as missing_phone,
        case when null::varchar is null then true else false end as missing_insurance,

        -- Validity checks
        case when age < 0 or age > 130 then true else false end as invalid_age,
        case when gender not in ('male', 'female', 'other', 'unknown') then true else false end as invalid_gender,
        case
            when email not like '%@%.%' then true else false
        end as invalid_email_format,

        -- Uniqueness check
        count(*) over (partition by email) as email_count

    from patients
),

flagged as (
    select
        customer_id,
        missing_first_name,
        missing_last_name,
        missing_dob,
        missing_email,
        missing_phone,
        missing_insurance,
        invalid_age,
        invalid_gender,
        invalid_email_format,
        case when email_count > 1 then true else false end as duplicate_email,

        -- Overall flag
        case
            when missing_first_name or missing_last_name or missing_dob
                or invalid_age or invalid_gender or invalid_email_format
                or email_count > 1
            then true
            else false
        end as has_data_quality_issue,

        current_timestamp as checked_at

    from dq_checks
)

select * from flagged
where has_data_quality_issue = true
  );
