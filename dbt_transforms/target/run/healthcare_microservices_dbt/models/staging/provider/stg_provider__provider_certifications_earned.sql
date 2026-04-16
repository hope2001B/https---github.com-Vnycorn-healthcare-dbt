
  
  create view "healthcare"."dev_staging"."stg_provider__provider_certifications_earned__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_DRIVER"."driver_achievements"
),
renamed as (
    select
        achievement_id,
        driver_id            as provider_id,
        achievement_type,
        achievement_name,
        description,
        badge_url,
        points_earned,
        bonus_earned,
        achieved_at,
        expires_at,
        is_displayed,
        created_at
    from source
)

select * from renamed
  );
