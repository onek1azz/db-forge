do $$
begin

	begin
		create sequence seq_dim_organizations;
		create table dim_organizations
		(
			id bigint not null primary key default nextval('public.seq_dim_organizations'),
			external_id bigint not null,
			name text not null,
			date_add timestamp not null default now()
		);


		comment on table dim_organizations is 'Организации';
		comment on column dim_organizations.id is 'Внутренний код';
		comment on column dim_organizations.external_id is 'Код в исходной базе';
		comment on column dim_organizations.name is 'Название';
		comment on column dim_organizations.date_add is 'Дата добавления';



		alter table dim_organizations add constraint uq_dim_organizations_external_id unique (external_id);

	exception when others then
		raise notice 'ошибка при создании организаций: %', sqlerrm;
		raise;
	end;


	-- должности
	begin
		create sequence seq_dim_jobs;
		create table dim_jobs
		(
			id bigint not null primary key default nextval('public.seq_dim_jobs'),
			external_id bigint not null,
			name text not null,
			date_add timestamp not null default now()
		);


		comment on table dim_jobs is 'Должности';
		comment on column dim_jobs.id is 'Внутренний код';
		comment on column dim_jobs.external_id is 'Код в исходной базе';
		comment on column dim_jobs.name is 'Название';
		comment on column dim_jobs.date_add is 'Дата добавления';


		alter table dim_jobs add constraint uq_dim_jobs_external_id unique (external_id);
	exception when others then
		raise notice 'ошибка при создании должностей: %', sqlerrm;
		raise;
	end;

	-- факты по продажам, выручка по орг и месяцу
	begin
		create sequence seq_fact_sales;
		create table fact_sales
		(
			id bigint not null primary key default nextval('public.seq_fact_sales'),
			time_id bigint not null,
			organization_id bigint not null,
			receipts_count integer not null,
			amount numeric(18, 2) not null
		);


		comment on table fact_sales is 'Факты по продажам';
		comment on column fact_sales.id is 'Уникальный код';
		comment on column fact_sales.time_id is 'Код временной отметки (месяц)';
		comment on column fact_sales.organization_id is 'Код организации';
		comment on column fact_sales.receipts_count is 'Количество чеков за месяц';
		comment on column fact_sales.amount is 'Выручка за месяц (сумма продаж минус возвраты)';

		alter table fact_sales add foreign key (time_id) references dim_time (id);
		alter table fact_sales add foreign key (organization_id) references dim_organizations (id);


	exception when others then
		raise notice 'ошибка при создании фактов по продажам: %', sqlerrm;
		raise;
	end;


	-- факты по персоналу, часы и смены по сотруднику, должности и месяцу
	begin
		create sequence seq_fact_staff;
		create table fact_staff
		(
			id bigint not null primary key default nextval('public.seq_fact_staff'),
			time_id bigint not null,
			employee_id bigint not null,
			job_id bigint not null,
			hours numeric(18, 2) not null,
			shifts_count integer not null
		);


		comment on table fact_staff is 'Факты по персоналу';
		comment on column fact_staff.id is 'Уникальный код';
		comment on column fact_staff.time_id is 'Код временной отметки (месяц)';
		comment on column fact_staff.employee_id is 'Код сотрудника';
		comment on column fact_staff.job_id is 'Код должности';
		comment on column fact_staff.hours is 'Отработанные часы за месяц';
		comment on column fact_staff.shifts_count is 'Количество смен за месяц';


		alter table fact_staff add foreign key (time_id) references dim_time (id);
		alter table fact_staff add foreign key (employee_id) references dim_employees (id);
		alter table fact_staff add foreign key (job_id) references dim_jobs (id);

	exception when others then
		raise notice 'ошибка при создании фактов по персоналу: %', sqlerrm;
		raise;
	end;

	commit;
end $$;