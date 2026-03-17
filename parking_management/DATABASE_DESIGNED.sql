CREATE DATABASE parking;

USE parking;

CREATE TABLE user_data (
	user_id int PRIMARY KEY auto_increment,
	user_name varchar(30),
	role ENUM('driver','owner') default('driver'),
    created_at timestamp default current_timestamp
);

CREATE TABLE vehicle(
	vehicle_number varchar(20) primary key,
    owner_name varchar(20), 
    vehicle_type varchar(20)
);

CREATE TABLE slot(
	slot_id varchar(10) PRIMARY KEY,
    slot_status ENUM('empty','filled') default ('empty')	
    
);


CREATE TABLE parking_session(
	session_id int auto_increment primary key,
	user_id int ,
	vehicle_number varchar(20),
    slot_id varchar(10),
    in_time datetime default current_timestamp,
    out_time datetime,
    foreign key (user_id) references user_data(user_id),
    foreign key (vehicle_number) references vehicle(vehicle_number),
    foreign key (slot_id) references slot(slot_id)
);

CREATE TABLE payment(
	payment_id int primary key auto_increment,
    session_id int,
    payment_mode enum('cash','online','card'),
    payment_status enum('succeed','pending') default('pending'),
    payment_time datetime default current_timestamp ,
    foreign key (session_id) references parking_session(session_id)
);


