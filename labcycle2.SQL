create database company;

use company;

create table regions(region_id INT primary key,region_name varchar(50) not null);

create table countries (country_id varchar(5) primary key ,country_name varchar(50) not null,region_id int,foreign key (region_id) references regions (region_id));

create table locations(location_id int primary key,street_address varchar(100),postal_code varchar(20),city varchar(50),state_province varchar (50),country_id varchar(50),foreign key (country_id) references countries (country_id));

create table departments(dep_id int primary key ,dep_name varchar(50),location_id int,foreign key (location_id) references locations (location_id));

create table jobs(job_id varchar(50) primary key,job_title varchar(50),min_salary decimal(10,2),max_salary decimal(10,2));

create table employees (emp_id int primary key, first_name varchar(50), last_name varchar(50), email varchar(100), phone_no varchar(20), hire_date date, job_id varchar(10), salary decimal(10,2), manager_id int, dep_id int, foreign key (job_id) references jobs(job_id), foreign key (manager_id) references employees(emp_id), foreign key (dep_id) references departments(dep_id));

create table dependents(dependent_id int primary key,first_name varchar(50),  last_name varchar(50),relationship varchar(30),emp_id int ,foreign key (emp_id) references employees (emp_id));


insert into regions values (1,'Asia'),(2,'India');

insert into countries values  ('IN','INDIA',1),('UK','UNITED KINGDOM',2);

insert into locations values  (1700,'mgroad','560001','Bangalore','Karnataka','IN'),(1800,'Oxford','W1','London','London','UK');

insert into departments values (1,'IT',1700),(2,'HR',1700),(3,'Finance',1800),(4,'Marketing',1800);

insert into jobs values ('IT_PROG','programmer',5000,20000), ('HR_REP','hr represent',4000,15000), ('FIN_ACC','Accountant',6000,18000), ('MKT_MAN','Marketing Manager',8000,25000);

insert into employees values (101,'Rahul','Sharma','rahul@gmail','999991','2022-01-10','IT_PROG',15000,NULL,1) ,(102,'Aisha','Khan','aisha@gmail','999992','2021-01-12','HR_REP',9000,101,2),(103,'Jhon','Smith','jhon@gmail','999993','2020-03-15','FIN_ACC',12000,101,3)'(102,'Priya','Nair','priya@gmail.com','99994','2023-04-18','IT_PROG',7000,101,1), (105,'David','Brown','david@gmail','999995','2022-05-20','MKT_MAN',22000,103,4);

insert into dependents values (1,'Anu','Sharma','Daughter',101),
(2,'Sara','Khan','wife',102);


1)select first_name,last_name from employees join departments using (dep_id) where (location_id=1700);
+------------+-----------+
| first_name | last_name |
+------------+-----------+
| Rahul      | Sharma    |
| Priya      | Nair      |
| Aisha      | Khan      |
+------------+-----------+

2)select first_name,last_name from employees join departments using (dep_id) where location_id<>1700;
+------------+-----------+
| first_name | last_name |
+------------+-----------+
| Jhon       | Smith     |
| David      | Brown     |
+------------+-----------+

3)select * from employees where salary = (select MAX(salary) from employees);
+--------+------------+-----------+-------------+----------+------------+---------+----------+------------+--------+
| emp_id | first_name | last_name | email       | phone_no | hire_date  | job_id  | salary   | manager_id | dep_id |
+--------+------------+-----------+-------------+----------+------------+---------+----------+------------+--------+
|    105 | David      | Brown     | david@gmail | 999995   | 2022-05-20 | MKT_MAN | 22000.00 |        103 |      4 |
+--------+------------+-----------+-------------+----------+------------+---------+----------+------------+--------+


4)select * from employees where salary > (select AVG (salary) from employees);
+--------+------------+-----------+-------------+----------+------------+---------+----------+------------+--------+
| emp_id | first_name | last_name | email       | phone_no | hire_date  | job_id  | salary   | manager_id | dep_id |
+--------+------------+-----------+-------------+----------+------------+---------+----------+------------+--------+
|    101 | Rahul      | Sharma    | rahul@gmail | 999991   | 2022-01-10 | IT_PROG | 15000.00 |       NULL |      1 |
|    105 | David      | Brown     | david@gmail | 999995   | 2022-05-20 | MKT_MAN | 22000.00 |        103 |      4 |
+--------+------------+-----------+-------------+----------+------------+---------+----------+------------+--------+



5)select distinct dep_id ,dep_name from departments  JOIN employees using (dep_id) where salary >1000;
+--------+-----------+
| dep_id | dep_name  |
+--------+-----------+
|      1 | IT        |
|      2 | HR        |
|      3 | Finance   |
|      4 | Marketing |
+--------+-----------+


6)select distinct dep_id ,dep_name from departments  where dep_id NOT IN (select dep_id from employees where salary > 1000);
Empty set (0.00 sec)


7)select * from employees where salary > ALL(select MIN(salary) from employees GROUP BY dep_id );
Empty set (0.00 sec)

8)select * from employees where salary >= ALL(select MAX(salary) from employees GROUP BY dep_id );
+--------+------------+-----------+-------------+----------+------------+---------+----------+------------+--------+
| emp_id | first_name | last_name | email       | phone_no | hire_date  | job_id  | salary   | manager_id | dep_id |
+--------+------------+-----------+-------------+----------+------------+---------+----------+------------+--------+
|    105 | David      | Brown     | david@gmail | 999995   | 2022-05-20 | MKT_MAN | 22000.00 |        103 |      4 |
+--------+------------+-----------+-------------+----------+------------+---------+----------+------------+--------+


9)select AVG(avg_salary) FROM (select AVG(salary) AS avg_salary from employees GROUP BY dep_id) AS dep_avg;
+------------------+
| AVG(avg_salary)  |
+------------------+
| 13500.0000000000 |
+------------------+


10)select first_name,salary,(select AVG (salary) from employees) AS avg_salary,salary-(select AVG(salary) from employees ) AS difference from employees;
+------------+----------+--------------+--------------+
| first_name | salary   | avg_salary   | difference   |
+------------+----------+--------------+--------------+
| Rahul      | 15000.00 | 13000.000000 |  2000.000000 |
| Aisha      |  9000.00 | 13000.000000 | -4000.000000 |
| Jhon       | 12000.00 | 13000.000000 | -1000.000000 |
| Priya      |  7000.00 | 13000.000000 | -6000.000000 |
| David      | 22000.00 | 13000.000000 |  9000.000000 |
+------------+----------+--------------+--------------+

11)select * from employees e where salary > (select AVG(salary) from employees where dep_id = e.dep_id);
+--------+------------+-----------+-------------+----------+------------+---------+----------+------------+--------+
| emp_id | first_name | last_name | email       | phone_no | hire_date  | job_id  | salary   | manager_id | dep_id |
+--------+------------+-----------+-------------+----------+------------+---------+----------+------------+--------+
|    101 | Rahul      | Sharma    | rahul@gmail | 999991   | 2022-01-10 | IT_PROG | 15000.00 |       NULL |      1 |
+--------+------------+-----------+-------------+----------+------------+---------+----------+------------+--------+


12)select * from employees where NOT EXISTS ( select * from dependents where dependents.emp_id=employees.emp_id);
+--------+------------+-----------+-------------+----------+------------+---------+----------+------------+--------+
| emp_id | first_name | last_name | email       | phone_no | hire_date  | job_id  | salary   | manager_id | dep_id |
+--------+------------+-----------+-------------+----------+------------+---------+----------+------------+--------+
|    103 | Jhon       | Smith     | jhon@gmail  | 999993   | 2020-03-15 | FIN_ACC | 12000.00 |        101 |      3 |
|    104 | Priya      | Nair      | priya@gmail | 999994   | 2023-04-18 | IT_PROG |  7000.00 |        101 |      1 |
|    105 | David      | Brown     | david@gmail | 999995   | 2022-05-20 | MKT_MAN | 22000.00 |        103 |      4 |
+--------+------------+-----------+-------------+----------+------------+---------+----------+------------+--------+


13)select e.first_name,e.last_name,d.dep_name from employees e join departments d ON e.dep_id=d.dep_id where e.dep_id IN(1,2,3);
+------------+-----------+----------+
| first_name | last_name | dep_name |
+------------+-----------+----------+
| Rahul      | Sharma    | IT       |
| Priya      | Nair      | IT       |
| Aisha      | Khan      | HR       |
| Jhon       | Smith     | Finance  |
+------------+-----------+----------+

14)SELECT e.first_name,e.last_name,j.job_title,d.dep_name FROM employees e JOIN jobs j ON e.job_id=j.job_id JOIN departments d ON  e.dep_id=d.dep_id WHERE e.dep_id IN (1,2,3) AND e.salary>100000;
Empty set (0.04 sec)


15)SELECT d.dep_name,l.street_address,l.postal_code,c.country_name,r.region_name FROM departments d JOIN locations l ON d.location_id=l.location_id JOIN  countries c ON l.country_id=c.country_id JOIN regions r ON c.region_id=r.region_id;
+-----------+----------------+-------------+----------------+-------------+
| dep_name  | street_address | postal_code | country_name   | region_name |
+-----------+----------------+-------------+----------------+-------------+
| IT        | mgroad         | 560001      | INDIA          | Asia        |
| HR        | mgroad         | 560001      | INDIA          | Asia        |
| Finance   | Oxford         | W1          | UNITED KINGDOM | India       |
| Marketing | Oxford         | W1          | UNITED KINGDOM | India       |
+-----------+----------------+-------------+----------------+-------------+


16)SELECT e.first_name,e.last_name,e.dep_id,d.dep_name FROM employees e LEFT JOIN departments d ON e.dep_id=d.dep_id;
+------------+-----------+--------+-----------+
| first_name | last_name | dep_id | dep_name  |
+------------+-----------+--------+-----------+
| Rahul      | Sharma    |      1 | IT        |
| Aisha      | Khan      |      2 | HR        |
| Jhon       | Smith     |      3 | Finance   |
| Priya      | Nair      |      1 | IT        |
| David      | Brown     |      4 | Marketing |
+------------+-----------+--------+-----------+


17)SELECT e.first_name,e.last_name,d.dep_name,l.city,l.state_province FROM employees e JOIN departments d ON e.dep_id=d.dep_id  JOIN locations l ON d.location_id=l.location_id WHERE e.first_name LIKE '%z%';
Empty set (0.00 sec)

18)SELECT e.first_name,e.last_name,d.dep_id,d.dep_name FROM departments d LEFT JOIN employees e ON d.dep_id=e.dep_id;
+------------+-----------+--------+-----------+
| first_name | last_name | dep_id | dep_name  |
+------------+-----------+--------+-----------+
| Rahul      | Sharma    |      1 | IT        |
| Priya      | Nair      |      1 | IT        |
| Aisha      | Khan      |      2 | HR        |
| Jhon       | Smith     |      3 | Finance   |
| David      | Brown     |      4 | Marketing |
+------------+-----------+--------+-----------+


19)SELECT e.first_name AS employee_name,m.first_name AS manager_name FROM employees e LEFT JOIN employees m ON e.manager_id=m.emp_id;
+---------------+--------------+
| employee_name | manager_name |
+---------------+--------------+
| Rahul         | NULL         |
| Aisha         | Rahul        |
| Jhon          | Rahul        |
| Priya         | Rahul        |
| David         | Jhon         |
+---------------+--------------+


20)SELECT first_name,last_name,dep_id FROM employees WHERE dep_id=(SELECT dep_id FROM employees WHERE last_name='Smith');
+------------+-----------+--------+
| first_name | last_name | dep_id |
+------------+-----------+--------+
| Jhon       | Smith     |      3 |
+------------+-----------+--------+


21)SELECT j.job_title,e.first_name,(j.max_salary-e.salary) AS salary_difference FROM employees e JOIN jobs j ON e.job_id=j.job_id;
+-------------------+------------+-------------------+
| job_title         | first_name | salary_difference |
+-------------------+------------+-------------------+
| Accountant        | Jhon       |           6000.00 |
| hr represent      | Aisha      |           6000.00 |
| programmer        | Rahul      |           5000.00 |
| programmer        | Priya      |          13000.00 |
| Marketing Manager | David      |           3000.00 |
+-------------------+------------+-------------------+


ALTER TABLE employees ADD commission DECIMAL(10,2);
UPDATE employees SET commission=2000 WHERE emp_id=101;
UPDATE employees SET commission=NULL WHERE emp_id=102;
UPDATE employees SET commission=1500 WHERE emp_id=103;
UPDATE employees SET commission=NULL WHERE emp_id=104;
UPDATE employees SET commission=3000 WHERE emp_id=105;





22)SELECT d.dep_name,AVG(e.salary) AS avg_salary,COUNT(e.commission) AS commission_count FROM departments d LEFT JOIN employees e ON d.dep_id=e.dep_id GROUP BY d.dep_name;
+-----------+--------------+------------------+
| dep_name  | avg_salary   | commission_count |
+-----------+--------------+------------------+
| IT        | 11000.000000 |                1 |
| HR        |  9000.000000 |                0 |
| Finance   | 12000.000000 |                1 |
| Marketing | 22000.000000 |                1 |
+-----------+--------------+------------------+

23)CREATE OR REPLACE VIEW delhi_emp AS SELECT e.emp_id,e.first_name,e.phone_no,j.job_title,d.dep_name,m.first_name AS manager_name FROM employees e JOIN jobs j ON e.job_id=j.job_id JOIN  departments d ON e.dep_id=d.dep_id JOIN locations l ON d.location_id=l.location_id LEFT JOIN employees m ON e.manager_id=m.emp_id WHERE l.city='London';

24)SELECT first_name FROM delhi_emp WHERE job_title='Marketing Manager' AND dep_name='Marketing';
+------------+
| first_name |
+------------+
| David      |
+------------+


25)UPDATE employees SET phone_no='99999' WHERE first_name='John';
Query OK, 0 rows affected (0.04 sec)


26)SELECT * FROM employees e WHERE NOT EXISTS (SELECT * FROM dependents d WHERE d.emp_id=e.emp_id);
+--------+------------+-----------+-------------+----------+------------+---------+----------+------------+--------+------------+
| emp_id | first_name | last_name | email       | phone_no | hire_date  | job_id  | salary   | manager_id | dep_id | commission |
+--------+------------+-----------+-------------+----------+------------+---------+----------+------------+--------+------------+
|    103 | Jhon       | Smith     | jhon@gmail  | 999993   | 2020-03-15 | FIN_ACC | 12000.00 |        101 |      3 |    1500.00 |
|    104 | Priya      | Nair      | priya@gmail | 999994   | 2023-04-18 | IT_PROG |  7000.00 |        101 |      1 |       NULL |
|    105 | David      | Brown     | david@gmail | 999995   | 2022-05-20 | MKT_MAN | 22000.00 |        103 |      4 |    3000.00 |
+--------+------------+-----------+-------------+----------+------------+---------+----------+------------+--------+------------+


27)SELECT * FROM employees WHERE manager_id = 101 UNION SELECT * FROM employees WHERE manager_id = 201;
+--------+------------+-----------+-------------+----------+------------+---------+----------+------------+--------+------------+
| emp_id | first_name | last_name | email       | phone_no | hire_date  | job_id  | salary   | manager_id | dep_id | commission |
+--------+------------+-----------+-------------+----------+------------+---------+----------+------------+--------+------------+
|    102 | Aisha      | Khan      | aisha@gmail | 999992   | 2021-01-12 | HR_REP  |  9000.00 |        101 |      2 |       NULL |
|    103 | Jhon       | Smith     | jhon@gmail  | 999993   | 2020-03-15 | FIN_ACC | 12000.00 |        101 |      3 |    1500.00 |
|    104 | Priya      | Nair      | priya@gmail | 999994   | 2023-04-18 | IT_PROG |  7000.00 |        101 |      1 |       NULL |
+--------+------------+-----------+-------------+----------+------------+---------+----------+------------+--------+------------+


28)SELECT * FROM employees e WHERE EXISTS (SELECT * FROM dependents d WHERE d.emp_id = e.emp_id);
+--------+------------+-----------+-------------+----------+------------+---------+----------+------------+--------+------------+
| emp_id | first_name | last_name | email       | phone_no | hire_date  | job_id  | salary   | manager_id | dep_id | commission |
+--------+------------+-----------+-------------+----------+------------+---------+----------+------------+--------+------------+
|    101 | Rahul      | Sharma    | rahul@gmail | 999991   | 2022-01-10 | IT_PROG | 15000.00 |       NULL |      1 |    2000.00 |
|    102 | Aisha      | Khan      | aisha@gmail | 999992   | 2021-01-12 | HR_REP  |  9000.00 |        101 |      2 |       NULL |
+--------+------------+-----------+-------------+----------+------------+---------+----------+------------+--------+------------+





