use nidhi2;
SHOW CREATE TABLE hospitals;
select * from hospitals limit 10;

update hospitals set paid_amount = paid_amount * 1.05
where payment_method = 'Insurance';

update hospitals set age= null where age <1;

delete from hospitals where billing_amount=0;

select round(sum(billing_amount),2) as total_revenue from hospitals;

select round(sum(paid_amount),2) as paid_revenue from hospitals;

select sum(billing_amount - paid_amount) as outstanding_revenue from hospitals;

select doctor_id,doctor_name,sum(billing_amount) as total_revenue,sum(paid_amount) as paid_revenue, 
sum(billing_amount - paid_amount) as outstanding_revenue 
from hospitals group by doctor_id, doctor_name order by total_revenue desc;

select department, sum(billing_amount) as total_revenue,sum(paid_amount) as paid_revenue, 
sum(billing_amount - paid_amount) as outstanding_revenue
from hospitals group by department order by total_revenue desc;

select patient_id,patient_name, sum(billing_amount) as total_revenue from hospitals
group by patient_id,patient_name order by total_revenue desc limit 10;

select date_format(str_to_date(visit_date, '%m/%d/%y'), '%y-%m') as month, sum(billing_amount) as monthly_revenue
from hospitals group by date_format(str_to_date(visit_date, '%m/%d/%y'), '%y-%m') order by month;

select avg(billing_amount) as avg_billing, visit_type from hospitals group by visit_type order by avg(billing_amount) desc;

select count(follow_up_flag) as count_of_followups from hospitals where follow_up_flag=1;

select patient_name,doctor_name, department from hospitals;

select procedure_description, billing_amount from hospitals where procedure_description is not null;

select patient_id, patient_name from hospitals
group by patient_id, patient_name having count(visit_id) > 1;

select patient_id,patient_name,count(visit_id) as total_visits from hospitals
group by patient_id, patient_name having count(visit_id) > (select avg(visit_count)
from (select count(visit_id) as visit_count from hospitals group by patient_id) as x);

select * from hospitals h where billing_amount > (
select avg(billing_amount) from hospitals where patient_id = h.patient_id);

select doctor_id, doctor_name, sum(billing_amount) as doctor_revenue from hospitals
group by doctor_id, doctor_name having sum(billing_amount) > (
select avg(doctor_rev)
from (select sum(billing_amount) as doctor_rev from hospitals
        group by doctor_id, doctor_name) as x);

#top 5 earning doctors
select doctor_id, doctor_name, sum(billing_amount) as doctor_revenue from hospitals
group by doctor_id, doctor_name order by doctor_revenue desc limit 5;

select visit_date, sum(billing_amount) as daily_revenue,
sum(sum(billing_amount)) over (order by visit_date) as running_total_revenue from hospitals
group by visit_date order by visit_date;

#Ranking doctors based on total revenue
select doctor_id,doctor_name,total_revenue,rank() over (order by total_revenue desc) as revenue_rank
from (select doctor_id,doctor_name,sum(billing_amount) as total_revenue
from hospitals group by doctor_id, doctor_name) t
order by total_revenue desc;

#Lag/Lead analysis of daily revenue for trend detection
select visit_date, sum(billing_amount) as daily_revenue,
lag(sum(billing_amount)) over (order by visit_date) as prev_day_revenue,
lead(sum(billing_amount)) over (order by visit_date) as next_day_revenue,
sum(billing_amount) - lag(sum(billing_amount)) over (order by visit_date) as change_from_prev_day,
sum(billing_amount) - lead(sum(billing_amount)) over (order by visit_date) as change_to_next_day
from hospitals group by visit_date order by visit_date;

#monthly billing summary view
create view monthly_billing_summmary as
select
    date_format(str_to_date(visit_date, '%c/%e/%Y'), '%Y-%m-01') as month_start,
    year(str_to_date(visit_date, '%c/%e/%Y')) as year,
    month(str_to_date(visit_date, '%c/%e/%Y')) as month,
    count(distinct visit_id) as total_visits,
    sum(billing_amount) as total_billing,
    sum(paid_amount) as total_paid,
    sum(billing_amount - paid_amount) as total_outstanding,
    avg(billing_amount) as avg_bill_per_visit
from hospitals group by
    date_format(str_to_date(visit_date, '%c/%e/%Y'), '%Y-%m-01'),
    year(str_to_date(visit_date, '%c/%e/%Y')),
    month(str_to_date(visit_date, '%c/%e/%Y'))
order by month_start;
select * from monthly_billing_summmary;

#doctor_Performance view (total visits, revenue, avg billing)
create view doctor_performance as
select
    doctor_id,
    doctor_name,
    count(visit_id) as total_visits,
    sum(billing_amount) as total_revenue,
    avg(billing_amount) as avg_billing
from hospitals
group by doctor_id, doctor_name;
select * from doctor_performance;

#High_Value_Patients view (billing > ₹X threshold)
create view high_value_patients as
select
    patient_id,
    patient_name,
    sum(billing_amount) as total_billing
from hospitals
group by patient_id, patient_name
having sum(billing_amount) > 4700;
select * from high_value_patients;

#settle_payment(visit_id, amount) → updates paid_amount
delimiter $$
create procedure settle_payment(
    in p_visit_id int,
    in p_amount decimal(10,2)
)
begin
    update hospitals
    set paid_amount = p_amount
    where visit_id = p_visit_id;
end $$
delimiter ;
call settle_payment(1023, 2500.00);

#add_followup(visit_id) → flags visit for follow-up
delimiter $$
create procedure add_followup(
    in p_visit_id int
)
begin
    update hospitals
    set follow_up_flag = 1
    where visit_id = p_visit_id;
end $$
delimiter ;
call add_followup(1023);

create table audit_log (
    log_id int auto_increment primary key,
    visit_id int,
    old_billing decimal(10,2),
    new_billing decimal(10,2),
    changed_at timestamp default current_timestamp
);

#On UPDATE of billing_amount → insert into audit_log table
delimiter $$
create trigger trg_billing_update
after update on hospitals
for each row
begin
    if old.billing_amount <> new.billing_amount then
        insert into audit_log (visit_id, old_billing, new_billing)
        values (old.visit_id, old.billing_amount, new.billing_amount);
    end if;
end $$
delimiter ;

#On INSERT of a new visit → auto-calculate outstanding_amount
alter table hospitals add column outstanding_amount decimal(10,2);
delimiter $$
create trigger trg_calculate_outstanding
before insert on hospitals
for each row
begin
    set new.outstanding_amount = new.billing_amount - ifnull(new.paid_amount, 0);
end $$
delimiter ;





















