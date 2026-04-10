
  
  create view "food_delivery"."dev_staging"."stg_analytics__flag_assignments__dbt_tmp" as (
    

select * from "food_delivery"."RAW_ANALYTICS"."flag_assignments"
  );
