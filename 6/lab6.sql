--1
--docker exec -it oracle_vav bash
--cd /opt/oracle/homes/OraDBHome21cXE/network/admin
--dir (чтобы проверить что эти файлы есть)
--cat tnsnames.ora
--cat sqlnet.ora


--2
--sqlplus sys/oracle@//localhost:1521 as SYSDBA
--SELECT name, value FROM v$parameter; 
--show parameter


--3
--sqlplus sys/oracle@//localhost:1521/XE as SYSDBA
--SELECT tablespace_name FROM dba_tablespaces;
--SELECT file_name, tablespace_name FROM dba_data_files;
--SELECT role FROM dba_roles;
--SELECT username FROM dba_users;


--4
--docker inspect oracle_vav


--5

--cd /opt/oracle/homes/OraDBHome21cXE/network/admin

--
echo "
VAVCORE_XEPDB1 =
   (DESCRIPTION =
    (ADDRESS = (PROTOCOL = TCP)(HOST = localhost)(PORT = 1521))
    (CONNECT_DATA =
      (SERVER = DEDICATED)
       (SERVICE_NAME = XEPDB1)
    )
   )
 " >>  /opt/oracle/homes/OraDBHome21cXE/network/admin/tnsnames.ora


--cat tnsnames.ora | grep -A 5 "VAVCORE_XEPDB1"

--sqlplus VAVCORE@VAVCORE_XEPDB1


--7
--SELECT * FROM VAV_TABLE;

--8
--sqlplus system/oracle@VAVCORE_XEPDB1;

--help index;
--timing start;
--select * from DUAL;
--timing stop;



--9
--sqlplus VAVCORE@VAVCORE_XEPDB1
--describe VAV_TABLE;

--10
--SELECT segment_name, segment_type, tablespace_name, bytes/1024 as size_kb FROM user_segments;

--11
CREATE OR REPLACE VIEW user_segment_summary AS
SELECT
  COUNT(*) as total_segments,
  SUM(extents) as total_extents,
  SUM(blocks) as total_blocks,
  SUM(bytes)/1024 as total_size_kb
FROM
  user_segments;
/
drop view user_segment_summary;
--SELECT * FROM user_segment_summary;



