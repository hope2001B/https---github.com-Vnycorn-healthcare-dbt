
  
    
    

    create  table
      "food_delivery"."dev"."stg_columns__dbt_tmp"
  
    as (
      with

final as (

    
    

        (
            select
                cast('"food_delivery"."dev"."base_node_columns"' as TEXT) as _dbt_source_relation,

                /* No columns from any of the relations.
                   This star is only output during dbt compile, and exists to keep SQLFluff happy. */
                

                
                    cast("node_unique_id" as character varying(256)) as "node_unique_id" ,
                    cast("name" as character varying(256)) as "name" ,
                    cast("description" as character varying(256)) as "description" ,
                    cast("data_type" as character varying(256)) as "data_type" ,
                    cast("constraints" as character varying(256)) as "constraints" ,
                    cast("has_not_null_constraint" as BOOLEAN) as "has_not_null_constraint" ,
                    cast("constraints_count" as INTEGER) as "constraints_count" ,
                    cast("quote" as character varying(256)) as "quote" 

            from "food_delivery"."dev"."base_node_columns"

            
        )

        union all
        

        (
            select
                cast('"food_delivery"."dev"."base_source_columns"' as TEXT) as _dbt_source_relation,

                /* No columns from any of the relations.
                   This star is only output during dbt compile, and exists to keep SQLFluff happy. */
                

                
                    cast("node_unique_id" as character varying(256)) as "node_unique_id" ,
                    cast("name" as character varying(256)) as "name" ,
                    cast("description" as character varying(256)) as "description" ,
                    cast("data_type" as character varying(256)) as "data_type" ,
                    cast("constraints" as character varying(256)) as "constraints" ,
                    cast("has_not_null_constraint" as BOOLEAN) as "has_not_null_constraint" ,
                    cast("constraints_count" as INTEGER) as "constraints_count" ,
                    cast("quote" as character varying(256)) as "quote" 

            from "food_delivery"."dev"."base_source_columns"

            
        )

        
)

select * from final
    );
  
  