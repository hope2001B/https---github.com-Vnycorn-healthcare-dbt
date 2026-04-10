
  
    
    

    create  table
      "food_delivery"."dev_intermediate"."int_hospitals__hospital_operations__dbt_tmp"
  
    as (
      

with hospitals as (
    select * from "food_delivery"."dev_staging"."stg_hospital__hospitals"
),

departments as (
    select
        restaurant_id,
        count(*) as total_departments,
        sum(bed_count) as total_beds,
        sum(staff_count) as total_staff,
        sum(max_daily_appointments) as max_daily_appointments,
        sum(case when is_24_hours = true then 1 else 0 end) as departments_24hrs
    from "food_delivery"."dev_staging"."stg_hospital__hospital_departments"
    where is_active = true
    group by restaurant_id
),

appointments as (
    select
        restaurant_id,
        count(*) as total_appointments,
        sum(case when appointment_status = 'completed' then 1 else 0 end)
            as completed_appointments,
        sum(case when appointment_status = 'cancelled' then 1 else 0 end)
            as cancelled_appointments,
        sum(case when null::boolean = true then 1 else 0 end)
            as no_shows,
        avg(wait_time_minutes) as avg_wait_time,
        count(distinct customer_id) as unique_patients,
        count(distinct driver_id) as active_providers
    from "food_delivery"."dev_staging"."stg_appointments__appointments"
    group by restaurant_id
),

claims as (
    select
        restaurant_id,
        count(*) as total_claims,
        sum(billed_amount) as total_billed,
        sum(insurance_paid_amount) as total_insurance_paid,
        sum(patient_paid_amount) as total_patient_paid,
        sum(case when claim_status = 'denied' then 1 else 0 end) as denied_claims
    from "food_delivery"."dev_staging"."stg_claims__claims"
    group by restaurant_id
),

final as (
    select
        -- Hospital core info
        h.restaurant_id,
        h.restaurant_name,
        h.restaurant_type,
        h.health_permit,
        h.bed_capacity,
        h.city,
        h.state,
        h.has_emergency,
        h.has_icu,
        h.has_surgery,
        h.has_telehealth,
        h.is_active,
        h.is_accepting_patients,

        -- Department metrics
        coalesce(d.total_departments, 0) as total_departments,
        coalesce(d.total_beds, 0) as total_beds,
        coalesce(d.total_staff, 0) as total_staff,
        coalesce(d.max_daily_appointments, 0) as max_daily_appointments,
        coalesce(d.departments_24hrs, 0) as departments_24hrs,

        -- Appointment metrics
        coalesce(a.total_appointments, 0) as total_appointments,
        coalesce(a.completed_appointments, 0) as completed_appointments,
        coalesce(a.cancelled_appointments, 0) as cancelled_appointments,
        coalesce(a.no_shows, 0) as no_shows,
        round(a.avg_wait_time, 1) as avg_wait_time_minutes,
        coalesce(a.unique_patients, 0) as unique_patients_served,
        coalesce(a.active_providers, 0) as active_providers,

        -- Utilisation rate
        case
            when coalesce(d.max_daily_appointments, 0) = 0 then 0
            else round(
                100.0 * a.total_appointments / d.max_daily_appointments, 1
            )
        end as appointment_utilisation_rate,

        -- Financial metrics
        coalesce(c.total_claims, 0) as total_claims,
        coalesce(c.total_billed, 0) as total_billed,
        coalesce(c.total_insurance_paid, 0) as total_insurance_paid,
        coalesce(c.total_patient_paid, 0) as total_patient_paid,
        coalesce(c.denied_claims, 0) as denied_claims,

        -- Hospital performance tier
        case
            when round(a.avg_wait_time, 1) <= 15
                and coalesce(a.no_shows, 0) = 0 then 'excellent'
            when round(a.avg_wait_time, 1) <= 30 then 'good'
            when round(a.avg_wait_time, 1) <= 60 then 'average'
            else 'needs_improvement'
        end as performance_tier

    from hospitals h
    left join departments d on h.restaurant_id = d.restaurant_id
    left join appointments a on h.restaurant_id = a.restaurant_id
    left join claims c on h.restaurant_id = c.restaurant_id
)

select * from final
    );
  
  