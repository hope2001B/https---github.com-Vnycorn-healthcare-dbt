
  
  create view "healthcare"."dev_intermediate"."int_grievances__repeat_contacts__dbt_tmp" as (
    

/*
    Repeat Contact Analysis

    Identifies patients who contact support multiple times, analyzing
    patterns of repeat contact frequency, time between contacts, and
    whether repeat contacts are about the same or different issues.
    Key for understanding resolution quality and systemic issues.

    Grain: One row per ticket with repeat contact context
    Primary key: ticket_id
*/

with tickets as (
    select * from "healthcare"."dev_staging"."stg_grievances__grievance_tickets"
),

categories as (
    select * from "healthcare"."dev_staging"."stg_grievances__ticket_categories"
),

priorities as (
    select * from "healthcare"."dev_staging"."stg_grievances__ticket_priorities"
),

-- Window calculations for repeat contact detection
tickets_with_sequence as (
    select
        t.ticket_id,
        t.patient_id,
        t.appointment_id,
        t.category_id,
        cat.name as category_name,
        t.priority_id,
        pri.name as priority_name,
        t.channel,
        t.created_at,
        t.resolved_at,

        -- Ticket sequence per patient
        row_number() over (
            partition by t.patient_id order by t.created_at
        ) as patient_ticket_sequence,

        -- Total tickets per patient
        count(*) over (
            partition by t.patient_id
        ) as patient_total_tickets,

        -- Previous ticket info
        lag(t.ticket_id) over (
            partition by t.patient_id order by t.created_at
        ) as previous_ticket_id,

        lag(t.category_id) over (
            partition by t.patient_id order by t.created_at
        ) as previous_category_id,

        lag(t.created_at) over (
            partition by t.patient_id order by t.created_at
        ) as previous_ticket_created_at,

        lag(t.resolved_at) over (
            partition by t.patient_id order by t.created_at
        ) as previous_ticket_resolved_at,

        -- encounter-specific repeat contacts
        row_number() over (
            partition by t.patient_id, t.appointment_id order by t.created_at
        ) as encounter_ticket_sequence,

        count(*) over (
            partition by t.patient_id, t.appointment_id
        ) as encounter_total_tickets

    from tickets t
    left join categories cat on t.category_id = cat.category_id
    left join priorities pri on t.priority_id = pri.priority_id
),

final as (
    select
        ticket_id,
        


    MD5(
        COALESCE(CAST(ticket_id AS VARCHAR), '_NULL_')
    )

 as repeat_contact_key,
        patient_id,
        appointment_id,
        category_id,
        category_name,
        priority_id,
        priority_name,
        channel,
        created_at,
        resolved_at,

        -- Sequence info
        patient_ticket_sequence,
        patient_total_tickets,
        encounter_ticket_sequence,
        encounter_total_tickets,

        -- Repeat contact flags
        case when patient_ticket_sequence > 1 then true else false end as is_repeat_contact,
        case when encounter_ticket_sequence > 1 then true else false end as is_repeat_for_same_encounter,
        case
            when previous_category_id is not null and previous_category_id = category_id
            then true
            else false
        end as is_same_category_repeat,

        -- Time between contacts
        case
            when previous_ticket_created_at is not null
            then date_diff('hour', previous_ticket_created_at, created_at)
            else null
        end as hours_since_previous_contact,

        -- Quick repeat (within 24 hours)
        case
            when previous_ticket_created_at is not null
                 and date_diff('hour', previous_ticket_created_at, created_at) <= 24
            then true
            else false
        end as is_quick_repeat,

        -- Reopen indicator (new ticket within 48h of previous resolution)
        case
            when previous_ticket_resolved_at is not null
                 and date_diff('hour', previous_ticket_resolved_at, created_at) <= 48
            then true
            else false
        end as is_likely_reopen,

        -- patient contact frequency tier
        case
            when patient_total_tickets = 1 then 'single_contact'
            when patient_total_tickets between 2 and 3 then 'occasional'
            when patient_total_tickets between 4 and 6 then 'frequent'
            else 'chronic'
        end as contact_frequency_tier,

        -- Date dimensions
        date(created_at) as ticket_date

    from tickets_with_sequence
)

select * from final
  );
