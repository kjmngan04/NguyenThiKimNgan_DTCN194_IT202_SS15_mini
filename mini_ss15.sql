create database mini_ss15;
use mini_ss15;

create table students (
student_id VARCHAR(5) PRIMARY KEY,
full_name VARCHAR(50) NOT NULL,
total_debt DECIMAL(10,2) DEFAULT 0
);

create table subjects (
subject_id VARCHAR(5) PRIMARY KEY,
subject_name VARCHAR(50) NOT NULL,
credits INT CHECK (credits > 0)
);

create table grades (
student_id VARCHAR(5),
subject_id VARCHAR(5),
score DECIMAL(4,2) CHECK (score BETWEEN 0 AND 10),
PRIMARY KEY (student_id, subject_id),
foreign key (student_id) references students(student_id),
foreign key (subject_id) references subjects(subject_id)
);

create table grade_log (
log_id INT PRIMARY KEY AUTO_INCREMENT,
student_id VARCHAR(5),
old_score DECIMAL(4,2),
new_score DECIMAL(4,2),
change_date DATETIME DEFAULT CURRENT_TIMESTAMP,
foreign key (student_id) references students(student_id)
);
-- câu 1
delimiter //
create trigger tg_check_score
BEFORE INSERT on grades
for each row
begin
	if new.score < 0 then
    set new.score = 0;
    end if;
    
    if new.score > 10 then
    set new.score = 10;
    end if;
end//
delimiter ;

-- kiểm tra câu 1
select * from grades;
insert into grades values ('SV01', 'MH01', 15);

-- câu 2
start transaction;
insert into students (student_id, full_name )
values ('SV02',  'Ha Bich Ngoc');
update students
set total_debt = 5000000
where student_id = 'SV02';
commit;
-- kiểm tra câu 2
select * from students;

-- câu 3
delimiter //
create trigger tg_log_grade_update 
AFTER UPDATE on grades
for each row
begin
if old.score <> new.score then
insert into grade_log (student_id, old_score , new_score, change_date)
values (old.student_id, old.score, new.score, now());
end if;
end //
delimiter ;
-- kiểm tra câu 3
insert into students 
values ('SV01','Nguyen Van A',300000);

insert into subjects 
values ('CL1','Toan',8);

insert into grades 
values('SV01','CL1',7);

insert into grade_log 
values (1,'SV01',8,7, NULL);

update grades
set score = 8
where student_id = 'SV01';

update grades
set score = 5
where student_id = 'SV01';
select * from grade_log;

-- câu 4
delimiter //
create Procedure sp_pay_tuition ()
begin
declare current_debt decimal(18, 2);

start transaction;

update students
set total_debt = total_debt - 2000000
where student_id = 'SV01';

select total_debt into current_debt 
from students 
where student_id = 'SV01';

if current_debt < 0 then
rollback;
else
commit;
end if;
end //
delimiter ;



