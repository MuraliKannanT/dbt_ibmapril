{% macro test_valid_euro(model, column_name, uscol) %}
select  * from {{ model }}
 where 
round({{uscol}},0) != round({{column_name}}/0.86,0)

{% endmacro %}