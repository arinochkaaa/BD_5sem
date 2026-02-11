
--тесты
SELECT * FROM dictionary WHERE TABLE_NAME LIKE '%PRIV%';

SELECT con_id, name, open_mode, restricted, open_time FROM v$pdbs ORDER BY con_id;

SELECT pdb_name, status FROM cdb_pdbs;

SELECT instance_name, host_name, status FROM v$instance;


CREATE PLUGGABLE DATABASE VAVPDB 
ADMIN USER pdbadmin IDENTIFIED BY oracle
FILE_NAME_CONVERT = ('/opt/oracle/oradata/XE/pdbseed/', '/opt/oracle/oradata/XE/VAVPDB/');

--1
SELECT name, open_mode, restricted, open_time 
FROM v$pdbs;

--2
SELECT instance_name, host_name, version, status, startup_time 
FROM v$instance;

--3
SELECT comp_id, comp_name, version, status 
FROM dba_registry 
ORDER BY comp_id;

--4
-- через database configuration assistant

ALTER PLUGGABLE DATABASE VAVPDB OPEN;

--5
SELECT name, open_mode, restricted 
FROM v$pdbs 
WHERE name = 'VAVPDB';

--6

ALTER PLUGGABLE DATABASE VAVPDB OPEN;

ALTER PLUGGABLE DATABASE VAVPDB OPEN READ WRITE;

-- Переключение в PDB
ALTER SESSION SET CONTAINER = VAVPDB; 

-- Табличные пространства
CREATE TABLESPACE TS_VAV_DATA
DATAFILE 'ts_vav_data02.dbf' SIZE 100M
AUTOEXTEND ON NEXT 10M;

drop TABLESPACE TS_VAV_DATA including contents and datafiles;

CREATE TABLESPACE TS_VAV_INDEX
DATAFILE 'ts_vav_index01.dbf' SIZE 50M
AUTOEXTEND ON NEXT 5M;

drop TABLESPACE TS_VAV_INDEX including contents and datafiles;
-- Роль
CREATE ROLE RL_VAVCORE;
ALTER ROLE RL_VAVCORE;
GRANT CREATE SESSION, CREATE TABLE, CREATE VIEW, CREATE PROCEDURE TO RL_VAVCORE;

-- Профиль безопасности
CREATE PROFILE PF_VAVUSER LIMIT
SESSIONS_PER_USER 3
FAILED_LOGIN_ATTEMPTS 5
PASSWORD_LIFE_TIME 180;
---------------------------
drop profile PF_VAVUSER;
-- Пользователь

create USER U1_VAV_PDB IDENTIFIED BY "1"
DEFAULT TABLESPACE TS_VAV_DATA
TEMPORARY TABLESPACE TEMP
QUOTA UNLIMITED ON TS_VAV_DATA
QUOTA 50M ON TS_VAV_INDEX
PROFILE PF_VAVUSER;

--del
drop user U1_VAV_PDB cascade;

-- Назначение роли
GRANT RL_VAVCORE TO U1_VAV_PDB;

SELECT username, account_status, profile, authentication_type 
FROM dba_users 
WHERE username = 'U1_VAV_PDB';

SELECT * FROM dba_role_privs WHERE grantee = 'U1_VAV_PDB';

SELECT * FROM dba_sys_privs WHERE grantee = 'U1_VAV_PDB';
--------
drop role RL_VAVCORE;

--7
-- подключиться как SYS

SELECT name, pdb, network_name
FROM v$services 
ORDER BY name;

--VAV_PDB
SELECT u.username, u.con_id, p.name AS pdb_name
FROM cdb_users u
JOIN v$pdbs p ON u.con_id = p.con_id
WHERE u.username = 'U1_VAV_PDB';

ALTER USER U1_VAV_PDB ACCOUNT UNLOCK;



ALTER SYSTEM REGISTER; 

SELECT username, account_status, password_versions, lock_date , profile
FROM dba_users 
WHERE username = 'U1_VAV_PDB';

-- подключиться через вкладку Connections

-- Создание таблицы
CREATE TABLE VAV_table (
    id NUMBER PRIMARY KEY,
    name VARCHAR2(50),
    created_date DATE DEFAULT SYSDATE
) TABLESPACE TS_VAV_DATA;

-- Вставка данных
INSERT INTO VAV_table (id, name) VALUES (1, 'Stroka pervaya');
INSERT INTO VAV_table (id, name) VALUES (2, 'Vtoraya stroka');
INSERT INTO VAV_table (id, name) VALUES (3, '52 stroka');

COMMIT;

SELECT * FROM VAV_table;

--8
-- выдача прав пользователю из SYS
GRANT SELECT ON dba_tablespaces TO U1_VAV_PDB;
GRANT SELECT ON dba_data_files TO U1_VAV_PDB;
GRANT SELECT ON user_tablespaces TO U1_VAV_PDB;

GRANT SELECT ON dba_temp_files TO U1_VAV_PDB;
GRANT SELECT ON role_sys_privs TO U1_VAV_PDB;
GRANT SELECT ON dba_profiles TO U1_VAV_PDB;
GRANT SELECT ON dba_users TO U1_VAV_PDB;
GRANT SELECT ON dba_role_privs TO U1_VAV_PDB;

-- Все табличные пространства
SELECT tablespace_name, status, contents FROM dba_tablespaces;

-- Все файлы БД
SELECT file_name, tablespace_name, bytes/1024/1024 as size_mb 
FROM dba_data_files
UNION ALL
SELECT file_name, tablespace_name, bytes/1024/1024 as size_mb 
FROM dba_temp_files;

-- Роли и привилегии
SELECT role, privilege, admin_option 
FROM role_sys_privs 
ORDER BY role, privilege;

-- Профили безопасности
SELECT profile, resource_name, limit 
FROM dba_profiles 
WHERE profile = 'PF_VAVUSER';

-- Пользователи и роли
SELECT username, default_tablespace, profile, created 
FROM dba_users 
WHERE username LIKE '%VAV%';

SELECT grantee, granted_role, default_role 
FROM dba_role_privs 
WHERE grantee LIKE '%VAV%';

--9
CONNECT sys@oracle AS SYSDBA
ALTER SESSION SET CONTAINER = CDB$ROOT;

SELECT name, cdb FROM v$database;
SELECT name, con_id FROM v$containers;
SELECT SYS_CONTEXT('USERENV', 'CON_NAME') FROM DUAL;


CREATE USER C##VAV IDENTIFIED BY "123" CONTAINER = ALL;
GRANT CREATE SESSION TO C##VAV CONTAINER = ALL;

-
ALTER SESSION SET CONTAINER = VAVPDB;
GRANT SELECT ON U1_VAV_PDB.VAV_table TO C##VAV CONTAINER=CURRENT;

SHOW CON_NAME;

CONNECT C##VAV@VAVPDB
SELECT * FROM U1_VAV_PDB.VAV_table;

--10
-- Удаление
ALTER SESSION SET CONTAINER = CDB$ROOT;
ALTER PLUGGABLE DATABASE VAVPDB CLOSE IMMEDIATE;

DROP PLUGGABLE DATABASE VAVPDB INCLUDING DATAFILES;

-- Проверка
SELECT name FROM v$pdbs WHERE name = 'VAV_PDB';

-- Проверка файлов
SELECT name FROM v$datafile WHERE name LIKE '%VAV_PDB%';
alter session set container = CDB$ROOT;
-- Удаление 
DROP USER C##VAV CASCADE;

-- Проверка удаления пользователя
SELECT username FROM dba_users WHERE username = 'C##VAV';