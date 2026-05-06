create table patients (
    patient_id char(5) primary key,
    full_name varchar(100) not null,
    admission_time datetime default current_timestamp
);

create table vitals_logs (
    log_id int auto_increment primary key,
    patient_id char(5),
    heart_rate int check (heart_rate > 0),
    blood_pressure varchar(10),
    record_time datetime default current_timestamp,
    
    foreign key (patient_id) references patients(patient_id)
);

create index idx_patient_time
on vitals_logs(patient_id, record_time desc);

create view er_dashboard_view as
select 
    p.patient_id,
    p.full_name,
    p.admission_time,

    coalesce(v.heart_rate, 'pending') as latest_heart_rate,
    coalesce(v.blood_pressure, 'pending') as latest_blood_pressure,
    v.record_time,

    case 
        when v.heart_rate > 120 or v.heart_rate < 50 then 'critical'
        when v.heart_rate is null then 'pending'
        else 'stable'
    end as urgency_level

from patients p
left join vitals_logs v
on p.patient_id = v.patient_id
and v.record_time = (
        select max(v2.record_time)
        from vitals_logs v2
        where v2.patient_id = p.patient_id
);

insert into er_dashboard_view (patient_id, full_name)
values ('bn999', 'test patient');

update er_dashboard_view
set latest_heart_rate = 80
where patient_id = 'bn001';