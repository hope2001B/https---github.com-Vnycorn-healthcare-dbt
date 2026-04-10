
  
    
    

    create  table
      "food_delivery"."dev_marts"."dim_grievance_category__dbt_tmp"
  
    as (
      

/*
    Ticket Category Dimension

    Support ticket category hierarchy with SLA and handling requirements.

    Grain: One row per ticket category
*/

with ticket_categories as (
    select * from "food_delivery"."dev_staging"."stg_grievances__ticket_categories"
),

category_metrics as (
    select
        category_id,
        count(*) as total_tickets,
        avg(datediff('minute', created_at, resolved_at)) as avg_resolution_time,
        sum(case when status_id = 3 then 1 else 0 end) as resolved_count
    from "food_delivery"."dev_staging"."stg_grievances__grievance_tickets"
    where resolved_at is not null
    group by category_id
),

final as (
    select
        -- Surrogate key
        md5(cast(coalesce(cast(tc.category_id as TEXT), '_dbt_utils_surrogate_key_null_') as TEXT)) as category_sk,
        
        -- Natural key
        tc.category_id,
        
        -- Category hierarchy

        tc.name as category_name,
        
        -- Metrics
        coalesce(cm.total_tickets, 0) as total_tickets,
        coalesce(cm.avg_resolution_time, 0) as avg_resolution_time,
        coalesce(cm.resolved_count, 0) as resolved_count,
        
        -- Resolution rate
        case 
            when cm.total_tickets > 0 
            then round(100.0 * cm.resolved_count / cm.total_tickets, 2)
            else 0 
        end as resolution_rate,
        
        -- Volume tier
        case
            when coalesce(cm.total_tickets, 0) >= 1000 then 'High Volume'
            when coalesce(cm.total_tickets, 0) >= 100 then 'Medium Volume'
            when coalesce(cm.total_tickets, 0) >= 10 then 'Low Volume'
            else 'Rare'
        end as volume_tier,
        
        -- Description
        tc.description,
        
        -- Status
        tc.is_active,
        
        -- Metadata
        tc.created_at,
        current_timestamp as dbt_updated_at
        
    from ticket_categories tc
    left join category_metrics cm on tc.category_id = cm.category_id
)

select * from final
    );
  
  