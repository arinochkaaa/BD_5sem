 --1
SELECT SUM(value) FROM v$sga;

--2
SELECT name, bytes from v$sgainfo; 

--3
SELECT component, granule_size FROM v$sga_dynamic_components;

--4 

SELECT pool, name, bytes FROM v$sgastat WHERE name = 'free memory' AND pool = 'shared pool';

--5
SHOW PARAMETER sga;

--6
show con_name;
alter SESSION set CONTAINER=CDB$ROOT;
alter SESSION set CONTAINER=VAVPDB;

ALTER SYSTEM set db_keep_cache_size = 50M;
ALTER SYSTEM set db_recycle_cache_size = 50M;

SELECT name, block_size, buffers FROM v$buffer_pool;

--7
CREATE TABLE keep_table (id NUMBER) STORAGE (BUFFER_POOL KEEP);

SELECT segment_name, segment_type, tablespace_name, buffer_pool FROM dba_segments WHERE segment_name = 'KEEP_TABLE';

DROP TABLE keep_table;

--8
CREATE TABLE default_table (id NUMBER);

SELECT segment_name, segment_type, tablespace_name, buffer_pool FROM dba_segments WHERE segment_name = 'DEFAULT_TABLE';

DROP TABLE default_table;



--9
SELECT name, value FROM v$parameter WHERE name = 'log_buffer';

--10
SELECT pool, name, bytes FROM v$sgastat WHERE name = 'free memory' AND pool = 'large pool';

--11
SELECT sid, serial#, username, server FROM v$session where type = 'USER';

--12
SELECT paddr, name, description FROM v$bgprocess WHERE paddr != '00';

--13
SELECT addr, spid, username, program FROM v$process WHERE background IS NULL;

--14
SHOW PARAMETER db_writer_processes;

--15
SELECT name FROM v$active_services;

--16
SHOW PARAMETER dispatchers;

--17
-- lsnrctl 
-- status

--18
-- cd /opt/oracle/homes/OraDBHome21cXE/network/admin 
-- cat listener.ora

--19
-- lsnrctl 
-- help 

--20
-- lsnrctl 
-- services
