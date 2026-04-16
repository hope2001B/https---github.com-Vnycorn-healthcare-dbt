
  
    
    

    create  table
      "healthcare"."dev_marts"."dim_provider_core__dbt_tmp"
  
    as (
      

with providers as (
    select * from "healthcare"."dev_staging"."stg_provider__providers"
),

ratings as (
    select
        provider_id,
        avg(overall_rating) as avg_rating,
        count(*) as total_ratings
    from "healthcare"."dev_staging"."stg_provider__provider_ratings"
    group by 1
),

final as (
    select
        p.provider_id,
        p.full_name,
        p.email,
        p.phone,
        p.provider_type,
        p.specialty,
        p.sub_specialty,
        case
            when p.board_certified then 'Yes'
            else 'No'
        end as board_certified,
        p.hire_date,
        p.status,
        coalesce(r.avg_rating, 0) as rating_average,
        coalesce(r.total_ratings, 0) as rating_count,
        p.created_at
    from providers p
    left join ratings r on p.provider_id = r.provider_id
)

select * from final
    );
  
  