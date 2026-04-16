
  
  create view "healthcare"."dev_staging"."stg_analytics__flag_assignments__dbt_tmp" as (
    

select * from "healthcare"."RAW_ANALYTICS"."flag_assignments"
  );
