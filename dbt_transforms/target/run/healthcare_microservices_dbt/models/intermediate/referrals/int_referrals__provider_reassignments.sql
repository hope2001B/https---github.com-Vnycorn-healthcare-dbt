
  
  create view "healthcare"."dev_intermediate"."int_referrals__provider_reassignments__dbt_tmp" as (
    

with encounters as (
    select * from "healthcare"."dev_staging"."stg_appointments__appointments"
),

encounter_assignments as (
    select * from "healthcare"."dev_staging"."stg_provider__provider_patient_assignments"
),

providers as (
    select * from "healthcare"."dev_staging"."stg_provider__providers"
),

assignment_counts as (
    select
        appointment_id,
        count(*) as total_assignments,
        count(distinct provider_id) as unique_providers_assigned
    from encounter_assignments
    group by appointment_id
),

first_assignment as (
    select
        appointment_id,
        provider_id as original_provider_id,
        event_timestamp as first_assigned_at,           -- fixed: was created_at (doesn't exist)
        case when accepted = true then 'accepted' else 'declined' end as first_assignment_status
    from (
        select *,
            row_number() over (partition by appointment_id order by event_timestamp) as rn
        from encounter_assignments
    ) ranked
    where rn = 1
),

last_assignment as (
    select
        appointment_id,
        provider_id as current_provider_id,
        event_timestamp as last_assigned_at,            -- fixed: was created_at (doesn't exist)
        case when accepted = true then 'accepted' else 'declined' end as last_assignment_status,
        decline_reason as last_assignment_reason        -- fixed: was declined_reason
    from (
        select *,
            row_number() over (partition by appointment_id order by event_timestamp desc) as rn
        from encounter_assignments
    ) ranked
    where rn = 1
),

final as (
    select
        o.appointment_id,
        o.appointment_id,
        o.provider_id                                     as delivering_provider_id,
        o.patient_id,
        o.facility_id,

        coalesce(ac.total_assignments, 0)               as total_assignments,
        coalesce(ac.unique_providers_assigned, 0)       as unique_providers_assigned,

        case when ac.total_assignments > 1 then true else false end as was_reassigned,
        case when ac.total_assignments > 1 then ac.total_assignments - 1 else 0 end as reassignment_count,

        fa.original_provider_id,
        fa.first_assigned_at,
        fa.first_assignment_status,
        dr_orig.first_name  as original_provider_first_name,
        dr_orig.last_name   as original_provider_last_name,
        cast(null as numeric) as original_provider_rating,

        la.current_provider_id,
        la.last_assigned_at,
        la.last_assignment_status,
        la.last_assignment_reason,
        dr_curr.first_name  as current_provider_first_name,
        dr_curr.last_name   as current_provider_last_name,
        cast(null as numeric) as current_provider_rating,

        case when fa.original_provider_id != la.current_provider_id
            then true else false end                    as provider_changed,

        case
            when fa.first_assigned_at is not null and la.last_assigned_at is not null
            then date_diff('minute', fa.first_assigned_at, la.last_assigned_at)
            else null
        end as total_reassignment_time_minutes,

        o.status            as encounter_status,
        o.distance_miles,
        o.estimated_duration_minutes,
        o.actual_duration_minutes,

        case
            when o.actual_duration_minutes is not null and o.estimated_duration_minutes is not null
            then o.actual_duration_minutes - o.estimated_duration_minutes
            else null
        end as duration_variance_minutes,

        case
            when o.actual_duration_minutes is not null and o.estimated_duration_minutes is not null
            then o.actual_duration_minutes <= o.estimated_duration_minutes
            else null
        end as is_on_time,

        o.total_amount,
        o.encounter_type,
        o.appointment_at,
        o.created_at        as encounter_created_at

    from encounters o
    left join assignment_counts ac  on o.appointment_id = ac.appointment_id
    left join first_assignment fa   on o.appointment_id = fa.appointment_id
    left join last_assignment la    on o.appointment_id = la.appointment_id
    left join providers dr_orig     on fa.original_provider_id = dr_orig.provider_id
    left join providers dr_curr     on la.current_provider_id  = dr_curr.provider_id
)

select * from final
  );
