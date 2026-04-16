
  
  create view "healthcare"."dev_staging"."stg_provider__provider_documents_hist__dbt_tmp" as (
    

select * from "healthcare"."RAW_DRIVER"."driver_documents_hist"
  );
