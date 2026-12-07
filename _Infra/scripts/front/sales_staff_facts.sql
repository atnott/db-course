do $$
begin

	begin
		drop table if exists dim_organizations cascade;
		drop sequence if exists seq_dim_organizations;
	
		create sequence seq_dim_organizations;
		create table dim_organizations
		(
			id bigint not null primary key default nextval('public.seq_dim_organizations'),
			external_id bigint not null,
			name text not null,
			date_add timestamp not null default now()
		);

		alter table dim_organizations
		add constraint uq_dim_organizations_external_id unique (external_id);
		
		comment on table dim_organizations is 'Таблица организаций';
		comment on column dim_organizations.id is 'Уникальный код';
		comment on column dim_organizations.external_id is 'Код в исходной базе';
		comment on column dim_organizations.name is 'Название';
		comment on column dim_organizations.date_add is 'Дата добавления';

	exception when others then
		raise notice 'Ошибка при создании организаций: %', sqlerrm;
		raise;
	end;


	begin
		drop table if exists fact_sales cascade;
		drop sequence if exists seq_fact_sales;
		
		create sequence seq_fact_sales;
		create table fact_sales
		(
			id bigint not null primary key default nextval('public.seq_fact_sales'),
			time_id bigint not null,
			organization_id bigint not null,
			receipts_count integer not null,
			amount numeric(20, 2) not null
		);
		
		alter table fact_sales 
		add constraint fk_fact_sales_time 
			foreign key (time_id)
			references dim_time(id);
			
		alter table fact_sales 
		add constraint fk_fact_sales_organization
			foreign key (organization_id)
			references dim_organizations(id);
			
			
		comment on table fact_sales is 'Факты по продажам';
		comment on column fact_sales.id is 'Уникальный код';
		comment on column fact_sales.time_id is 'Код временной отметки';
		comment on column fact_sales.organization_id is 'Код организации';
		comment on column fact_sales.receipts_count is 'Количество чеков';
		comment on column fact_sales.amount is 'Выручка за месяц';

	exception when others then
		raise notice 'Ошибка при создании фактов по продажам: %', sqlerrm;
		raise;
	end;


	begin
		drop table if exists fact_staff cascade;
		drop sequence if exists seq_fact_staff;
	
		create sequence seq_fact_staff;
		create table fact_staff
		(
			id bigint not null primary key default nextval('public.seq_fact_staff'),
			time_id bigint not null,
			employee_id bigint not null,
			hours numeric(18, 2) not null,
			shifts_count integer not null
		);
		
		alter table fact_staff 
		add constraint fk_fact_staff_time
			foreign key (time_id)
			references dim_time(id);
			
		alter table fact_staff 
		add constraint fk_fact_staff_employee
			foreign key (employee_id)
			references dim_employees(id);
			
	
		comment on table fact_staff is 'Таблица фактов по персоналу';
		comment on column fact_staff.id is 'Уникальный код';
		comment on column fact_staff.time_id is 'Код временной отметки';
		comment on column fact_staff.employee_id is 'Код сотрудника';
		comment on column fact_staff.hours is 'Отработанные часы за месяц';
		comment on column fact_staff.shifts_count is 'Количество смен за месяц';
			
	exception when others then
		raise notice 'Ошибка при создании фактов по персоналу: %', sqlerrm;
		raise;
	end;

end $$;
