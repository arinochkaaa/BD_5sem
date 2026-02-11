
SELECT 
    tablespace_name,
    file_name,
    bytes/1024/1024 AS size_mb,
    autoextensible,
    'DATA' AS file_type
FROM dba_data_files
UNION ALL
SELECT 
    tablespace_name,
    file_name,
    bytes/1024/1024 AS size_mb,
    autoextensible,
    'TEMP' AS file_type
FROM dba_temp_files
ORDER BY tablespace_name, file_type;
select * from dba_data_files;

--2
SELECT name FROM v$datafile WHERE rownum <= 5;
ALTER SESSION SET CONTAINER = VAVPDB;

CREATE TABLESPACE VAV_QDATA
DATAFILE '/opt/oracle/oradata/XE/XEPDB1/VAV_QDATA01.dbf' SIZE 10M
AUTOEXTEND OFF
OFFLINE;

ALTER TABLESPACE VAV_QDATA ONLINE;

CREATE USER VAV_User IDENTIFIED BY 1
DEFAULT TABLESPACE VAV_QDATA
QUOTA 2M ON VAV_QDATA;

GRANT CONNECT, RESOURCE TO VAV_User;

SELECT username FROM dba_users WHERE username = 'VAV_User';
-- Создаем таблицу
CREATE TABLE VAV_T1 (
    id NUMBER PRIMARY KEY,
    name VARCHAR2(50),
    created_date DATE DEFAULT SYSDATE
) TABLESPACE VAV_QDATA;

-- Добавляем данные
INSERT INTO VAV_T1 (id, name) VALUES (1, 'Arina');
INSERT INTO VAV_T1 (id, name) VALUES (2, 'Bernadsky Pavel Vladimirovich');
INSERT INTO VAV_T1 (id, name) VALUES (3, 'exam done successful;');
COMMIT;
select * from vav_t1;

--3
select * from user_segments;
--4
drop table VAV_T1;
select * from USER_RECYCLEBIN;
--5
flashback table VAV_T1 to before drop;
--6
begin 
for i in 4..10003 loop
insert into VAV_T1 (id,name)
values (i, 'random stroka' );
end loop;
commit;
end;
select count (*) from vav_t1;  
--7
select * from user_segments where segment_name='VAV_T1';
select * from user_extents;
--8
drop tablespace VAV_QDATA including contents and datafiles;
--9
select * from v$log order by group#;
--10
select * from v$logfile order by group#;
--11 выше
--12
ALTER SESSION SET CONTAINER = CDB$ROOT;
-- Создаем новую группу с 3 файлами
ALTER DATABASE ADD LOGFILE GROUP 4 (
    '/opt/oracle/oradata/XE/redo04a.log',
    '/opt/oracle/oradata/XE/redo04b.log',
    '/opt/oracle/oradata/XE/redo04c.log'
) SIZE 50M;


SELECT * FROM v$log WHERE group# = 4;
SELECT * FROM v$logfile WHERE group# = 4;

-- Переключаем на новую группу
ALTER SYSTEM SWITCH LOGFILE;
SELECT name, open_mode FROM v$pdbs;

-- Проверяем SCN
SELECT 
    group#,
    sequence#,
    first_change#,
    next_change#,
    status
FROM v$log
ORDER BY group#;

-- Записываем время переключения
SELECT SYSDATE AS switch_time FROM dual;
--13
SELECT group#, status FROM v$log WHERE group# = 4;

ALTER SYSTEM CHECKPOINT;
ALTER SYSTEM SWITCH LOGFILE;
-- Удаляем группу
ALTER DATABASE DROP LOGFILE GROUP 4;
ALTER SESSION SET CONTAINER = CDB$ROOT;
-- Проверяем удаление
SELECT * FROM v$log WHERE group# = 4;
SELECT * FROM v$logfile WHERE group# = 4;
--14
select * from v$database;
select * from v$instance;
--15
select * from v$archived_log;
--16
select * from v$instance;
--17, 18
--sqlplus +15,14
--19
select * from v$controlfile;
--20
ALTER SESSION SET CONTAINER = VAVPDB;
show parameter control;
select * from v$controlfile_record_section;
--21
show parameter spfile;
select * from v$parameter;
--22
--23
select * from v$pwfile_users;
show parameter remote_login_passwordfile;
--24
select * from v$diag_info;