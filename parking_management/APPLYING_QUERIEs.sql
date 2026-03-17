desc parking_session;
select * from parking_session;

desc payment;
desc slot;
desc user_data;
select * from vehicle;

use parking;
# what can be the possible questions for this particular system

#1 -> show all the parking session data of those who were drivers 
select u.user_name as user_name,p.*    from parking_session p
join user_data u
on u.user_id = p.user_id
order by p.session_id;

#5 -> Empty slots ka count nikalo.
select slot_status , count(slot_status) from slot
group by slot_status;

#7 -> Parking_session me total records kitne hain?
select count(session_id) from parking_session;

#8 -> Jinke out_time NULL hai un sessions ko show karo.
select count(session_id) from parking_session
where out_time is NULL;

#9 -> Aaj ke sessions show karo.
select * from parking_session
where date(in_time) = date('2026-02-25 18:20:00');


#10 -> Har parking session ke saath user_name show karo.
select ps.* , u.user_name from parking_session ps
join 
user_data u
on ps.user_id = u.user_id;


#11 -> Har session ke saath vehicle_type show karo.
select ps.* , v.vehicle_type from parking_session ps
join 
vehicle v
on ps.vehicle_number = v.vehicle_number;

#12 -> Kis user ne sabse zyada parking ki hai?
select u.user_name ,count(p.slot_id) as num_visit from  parking_session p
join user_data u 
on p.user_id = u.user_id
group by u.user_id
order by num_visit desc
limit 1;

#14 -> Kaunse slot me sabse zyada vehicles park huye?
select p.slot_id ,count(p.slot_id) as vehical_parked from  parking_session p
group by p.slot_id
order by vehical_parked desc
limit 1;


#15 -> Ek particular vehicle_number ka pura history show karo.
SELECT 
u.user_name,
v.vehicle_number,
v.vehicle_type,
ps.in_time,
ps.out_time,
ps.slot_id,
p.payment_mode,
p.payment_time
FROM parking_session ps
JOIN vehicle v
ON ps.vehicle_number = v.vehicle_number
JOIN user_data u
ON ps.user_id = u.user_id
LEFT JOIN payment p
ON ps.session_id = p.session_id
WHERE v.vehicle_number = 'ABC12AB1124';


#16 -> Aaj ka total parking count.
select count(*) as total_out_vehical from parking_session
where date(out_time) = date('2026-02-24 19:20:00');


#20 -> Online payment wale sessions show karo.
select *  from payment 
where payment_mode = 'online';

#21 -> Pending payments show karo.
select *  from payment 
where payment_status = 'pending';


#22 -> Total revenue per day.
select date(payment_time) , sum(timestampdiff(minute, ps.in_time,ps.out_time )*10) as amount  from payment p
join parking_session ps
on ps.session_id = p.session_id 
group by date(p.payment_time)
order by date(p.payment_time) asc;


#23 -> Total revenue per slot.
select ps.slot_id , sum(timestampdiff(minute, ps.in_time,ps.out_time )*10) as amount  from payment p
join 
parking_session ps
on ps.session_id = p.session_id 
group by ps.slot_id
order by amount  asc;



#24 -> Average parking duration per user.
SELECT 
    u.user_name,
    SUM(TIMESTAMPDIFF(MINUTE, p.in_time, p.out_time)) AS total_minutes_parked,
    ROUND(AVG(TIMESTAMPDIFF(MINUTE, p.in_time, p.out_time)),2) AS avg_minutes_parked
FROM user_data u
JOIN parking_session p
ON p.user_id = u.user_id
WHERE p.out_time IS NOT NULL
GROUP BY u.user_id, u.user_name
ORDER BY u.user_name;

#25 -> Most used vehicle.

select vehicle_type , count(*) as count_used from vehicle v
join parking_session p
on p.vehicle_number = v.vehicle_number
group by v.vehicle_type 
order by count_used desc
limit 1;

#27 -> Peak hour (kis hour me sabse zyada entry hui).
select hour(in_time) as peak_hours, count(*) as num_vehicle from parking_session p 
group by peak_hours
order by num_vehicle desc
limit 1;

#28 -> Daily vehicle count.
select date(in_time) as parking_date, count(*) as num_vehicle from parking_session p 
group by parking_date
order by parking_date;

#29 -> Weekly revenue.
select weekofyear(out_time) as parking_week, round(sum((timestampdiff(minute , in_time , out_time)/60)*100),2) as amount from parking_session p 
where out_time is not null
group by parking_week
order by parking_week;

#30 -> Average parking duration overall.
select avg(timestampdiff(minute , in_time , out_time)) as avg from parking_session;

#31 -> Drivers jinhone kabhi payment pending chhoda.
select user_name from user_data
where role = 'driver' and user_id in (
	select distinct user_id from parking_session p
    join payment pt
    on p.session_id = pt.session_id 
    where pt.payment_status = 'pending'
    );

#32 -> Current occupancy rate (%) calculate karo.
select  ROUND(
    (COUNT(*) * 100.0) / (SELECT COUNT(*) FROM slot),
2) AS occupancy_rate
FROM parking_session
WHERE out_time IS NULL;


#33 -> Last 7 days ka revenue trend.
SELECT 
	DATE(out_time) AS parking_date,
	SUM((TIMESTAMPDIFF(MINUTE,in_time,out_time)/60)*100) AS day_revenue,
	SUM(SUM((TIMESTAMPDIFF(MINUTE,in_time,out_time)/60)*100)) OVER (ORDER BY DATE(out_time)) AS running_trend
FROM parking_session
WHERE out_time IS NOT NULL
AND out_time >= (
        SELECT MAX(out_time) 
        FROM parking_session
    ) - INTERVAL 7 DAY
GROUP BY DATE(out_time)
ORDER BY parking_date;

#34 -> Vehicle type wise parking count.
select v.vehicle_type , count(distinct .vehicle_number) as count_of_vehicle from vehicle v
join parking_session p
on p.vehicle_number = v.vehicle_number
group by v.vehicle_type;


#36 -> Repeat visitors identify karo.
select u.user_name , count(*) as no_of_visit from user_data u
join parking_session p
on p.user_id = u.user_id
group by u.user_id
having no_of_visit > 1 ;


#37 -> First time visitors identify karo.
select u.user_name , count(*) as no_of_visit from user_data u
join parking_session p
on p.user_id = u.user_id
group by u.user_id
having no_of_visit = 1 ;

#38 -> Longest parked vehicle.
select u.user_name , p.session_id, timestampdiff(minute , in_time , out_time) as minute_parked from parking_session p
join user_data u
on u.user_id = p.user_id
order by minute_parked desc
limit 1;

#39 -> Shortest parking duration.
select u.user_name , p.session_id, timestampdiff(minute , in_time , out_time) as minute_parked from parking_session p
join user_data u
on u.user_id = p.user_id
order by minute_parked 
limit 1;

#41 -> Peak day of week identify karo 
select dayname(in_time) as parking_day , count(*) as vehicle_count from parking_session
group by parking_day
order by vehicle_count desc
limit 1;

#42 -> Agar ek slot me 2 active sessions ho gaye to detect karo.
select slot_id , count(*) as vehicle_count from parking_session 
where out_time is null
group by slot_id
having vehicle_count >1;

#43 -> Sessions jisme out_time in_time se chhota hai (invalid data).
select session_id  from parking_session 
where out_time < in_time;

#44 -> Duplicate vehicle entries detect karo.
select vehicle_number , count(vehicle_number) as count_vehicle from parking_session
group by vehicle_number
having count_vehicle >=2;

#45 -> Vehicles without payment.
select vehicle_number , user_id  from parking_session p
left join payment pt
on p.session_id = pt.session_id
where pt.session_id is null;

#46 -> Sessions without payment.
	
#47 -> Payment done but out_time NULL.

#48 -> Owner role user jinke zero sessions hain.
select user_name from user_data
where user_id not in (
	select distinct user_id from parking_session
    ) 
and role = 'owner';


#49 -> Slots jinke kabhi use nahi hua.

#50 -> Vehicles jo last 30 din me nahi aaye.
#51 -> Daily average revenue calculate karo.
#52 -> Rank drivers by total sessions.
#53 -> Top 3 revenue generating days.
#55 -> Running total revenue.
#56 -> Each user ka previous visit date.
#57 -> Time gap between consecutive visits.

#58 -> Ek single query likho jo admin dashboard me ye de:
	-- Total slots
	-- Occupied slots
	-- Empty slots
	-- Today revenue
	-- Active sessions count