
  
    
    

    create  table
      "food_delivery"."dev_intermediate"."int_appointments__appointment_lifecycle__dbt_tmp"
  
    as (
      

with appointments as (
    select * from "food_delivery"."dev_staging"."stg_appointments__appointments"
),

booking_events as (
    select
        customer_id,
        driver_id,
        count(*) as total_bookings,
        avg(days_until_appointment) as avg_days_to_appointment,
        sum(case when booking_status = 'rejected' then 1 else 0 end) as rejected_bookings,
        sum(case when booking_channel = 'online' then 1 else 0 end) as online_bookings,
        sum(case when booking_channel = 'phone' then 1 else 0 end) as phone_bookings,
        sum(case when booking_source = 'mobile_app' then 1 else 0 end) as app_bookings
    from "food_delivery"."dev_staging"."stg_appointments__appointment_booking_events"
    group by customer_id, driver_id
),

final as (
    select
        -- Keys
        a.order_id,
        a.customer_id,
        a.driver_id,
        a.restaurant_id,
        a.delivery_id,
        a.plan_id,

        -- Appointment details
        a.appointment_type,
        a.appointment_status,
        a.visit_type,
        a.specialty,
        a.department,
        a.chief_complaint,
        a.diagnosis_code,

        -- Scheduling
        a.appointment_date,
        a.appointment_start_time,
        a.duration_minutes,
        a.wait_time_minutes,

        -- Outcomes
        a.follow_up_required,
        a.follow_up_date,
        a.prescription_issued,
        a.referral_issued,
        null::boolean,
        a.cancellation_reason,
        null::varchar,

        -- Derived metrics
        case
            when a.actual_duration_minutes is not null
            then a.actual_duration_minutes - a.duration_minutes
            else null
        end as duration_variance_minutes,

        case
            when a.appointment_status = 'completed' then 'completed'
            when a.appointment_status = 'cancelled'
                and null::varchar = 'patient' then 'patient_cancelled'
            when a.appointment_status = 'cancelled'
                and null::varchar = 'provider' then 'provider_cancelled'
            when null::boolean = true then 'no_show'
            else a.appointment_status
        end as appointment_outcome,

        -- Appointment urgency
        case
            when a.appointment_type = 'emergency' then 'urgent'
            when a.appointment_type = 'follow_up' then 'routine'
            when a.appointment_type = 'specialist' then 'specialist'
            else 'standard'
        end as urgency_level,

        -- Booking metrics
        b.avg_days_to_appointment,
        b.online_bookings,
        b.phone_bookings,
        b.app_bookings,

        -- Timestamps
        a.created_at,
        a.updated_at

    from appointments a
    left join booking_events b
        on a.customer_id = b.customer_id
        and a.driver_id = b.driver_id
)

select * from final
    );
  
  