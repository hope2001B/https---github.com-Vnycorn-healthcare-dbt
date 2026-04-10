
  
    
    

    create  table
      "food_delivery"."dev_marts"."fct_patient_satisfaction_surveys__dbt_tmp"
  
    as (
      

/*
    CSAT Surveys Fact Table

    patient satisfaction survey responses with score and feedback details.

    Grain: One row per CSAT survey response
*/

with csat_surveys as (
    select * from "food_delivery"."dev_staging"."stg_grievances__patient_satisfaction_surveys"
),

support_tickets as (
    select * from "food_delivery"."dev_staging"."stg_grievances__grievance_tickets"
),

encounters as (
    select * from "food_delivery"."dev_staging"."stg_appointments__appointments"
),

final as (
    select
        -- Primary key
        md5(cast(coalesce(cast(cs.survey_id as TEXT), '_dbt_utils_surrogate_key_null_') as TEXT)) as csat_survey_sk,
        cs.survey_id,

        -- Foreign keys
        md5(cast(coalesce(cast(cs.ticket_id as TEXT), '_dbt_utils_surrogate_key_null_') as TEXT)) as ticket_sk,
        cs.ticket_id,
        md5(cast(coalesce(cast(cs.customer_id as TEXT), '_dbt_utils_surrogate_key_null_') as TEXT)) as patient_sk,
        cs.customer_id,
        md5(cast(coalesce(cast(st.ticket_id as TEXT), '_dbt_utils_surrogate_key_null_') as TEXT)) as encounter_sk,
        st.ticket_id,

        -- Date/Time keys
        date(cs.completed_at) as survey_date,
        hour(cs.completed_at) * 60 + minute(cs.completed_at) as survey_time,

        -- Survey details
        cs.rating as csat_score,
        cs.feedback as feedback_text,
        cs.agent_rating,

        -- Ticket context (when from support interaction)
        st.subject as ticket_subject,
        st.priority_id as ticket_priority,
        st.category_id as ticket_category_id,

        -- encounter context (when from encounter experience)
        o.total_amount as encounter_total,
        o.encounter_type,

        -- CSAT classification (assumes 1-5 scale)
        case
            when cs.rating = 5 then 'Very Satisfied'
            when cs.rating = 4 then 'Satisfied'
            when cs.rating = 3 then 'Neutral'
            when cs.rating = 2 then 'Dissatisfied'
            when cs.rating = 1 then 'Very Dissatisfied'
            else 'Unknown'
        end as satisfaction_level,

        -- Sentiment
        case
            when cs.rating >= 4 then 'Positive'
            when cs.rating = 3 then 'Neutral'
            when cs.rating <= 2 then 'Negative'
            else 'Unknown'
        end as sentiment,

        -- Promoter classification (NPS-like)
        case
            when cs.rating >= 4 then 'Promoter'
            when cs.rating = 3 then 'Passive'
            when cs.rating <= 2 then 'Detractor'
            else 'Unknown'
        end as promoter_category,

        -- Timing
        cs.completed_at,
        cs.sent_at,
        datediff('hour', cs.sent_at, cs.completed_at) as hours_to_response,

        -- Feedback analysis
        case when cs.feedback is not null and cs.feedback != '' then true else false end as has_feedback,
        length(coalesce(cs.feedback, '')) as feedback_length_chars,

        -- Response speed classification
        case
            when datediff('hour', cs.sent_at, cs.completed_at) <= 1 then 'Immediate'
            when datediff('hour', cs.sent_at, cs.completed_at) <= 24 then 'Same Day'
            when datediff('hour', cs.sent_at, cs.completed_at) <= 72 then 'Within 3 Days'
            else 'Delayed'
        end as response_speed_category,

        -- Flags
        case when cs.rating >= 4 then true else false end as is_satisfied,
        case when cs.rating <= 2 then true else false end as is_dissatisfied,
        case when cs.ticket_id is not null then true else false end as is_support_related,
        case when st.ticket_id is not null then true else false end as is_encounter_related,

        -- Temporal attributes
        cs.completed_at as created_at,

        -- Metadata
        current_timestamp as dbt_updated_at

    from csat_surveys cs
    left join support_tickets st on cs.ticket_id = st.ticket_id
    left join encounters o on st.ticket_id = o.appointment_id
)

select * from final
    );
  
  