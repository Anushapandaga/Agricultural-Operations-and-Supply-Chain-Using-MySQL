use unique_project;

show tables;

select *from farms;
select *from fields;

select f.farm_name,sum(fi.area_acres) from farms f join
fields fi on f.farm_id=fi.farm_id group by f.farm_name,fi.area_acres;

with cte_rank as
(select f.farm_name,sum(fi.area_acres) as total_acers from farms f join
fields fi on f.farm_id=fi.farm_id group by f.farm_name,fi.area_acres)
select *,dense_rank() over(partition by farm_name order by total_acers desc) as Rankkk from cte_Rank;