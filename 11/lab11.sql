ALTER PLUGGABLE DATABASE VAVPDB OPEN;

SET SERVEROUTPUT ON;
--1
select * from pulpit;
DECLARE

  PROCEDURE GET_TEACHERS_LOCAL(PCODE TEACHER.PULPIT%TYPE) IS
  BEGIN
    FOR i IN (SELECT * FROM TEACHER WHERE PULPIT = PCODE) LOOP
      DBMS_OUTPUT.PUT_LINE('Преподаватель: ' || i.TEACHER_NAME);
    END LOOP;
  END GET_TEACHERS_LOCAL;
  
BEGIN
 
  GET_TEACHERS_LOCAL('ИСиТ'); 
END;
/

--2
DECLARE
  FUNCTION get_num_teachers_local(pcode TEACHER.PULPIT%TYPE) RETURN NUMBER IS
    num NUMBER;
  BEGIN
  SELECT COUNT(*) INTO num FROM TEACHER WHERE PULPIT = PCODE;
RETURN num;
 END;
BEGIN
  DBMS_OUTPUT.PUT_LINE('Всего: ' || get_num_teachers_local('ИСиТ'));
END;
/



--3


create or replace PROCEDURE GET_TEACHERS(FCODE FACULTY.FACULTY%TYPE) IS
begin
    for i in (select * from TEACHER where PULPIT in (select PULPIT from PULPIT where FACULTY = FCODE))
        loop
            DBMS_OUTPUT.PUT_LINE(i.TEACHER_NAME);
        end loop;
end;


begin
  GET_TEACHERS('ЛХФ');
end;



create or replace procedure GET_SUBJECTS(PCODE SUBJECT.PULPIT%TYPE) is
begin
  for i in (select * from SUBJECT where PULPIT = PCODE)
    loop
      dbms_output.put_line(i.SUBJECT_NAME);
    end loop;
end;

begin
  GET_SUBJECTS('ИСиТ');
end;



--4


create or replace function GET_NUM_TEACHERS(FCODE FACULTY.FACULTY%TYPE) return number
is
  num number;
begin
  select count(*) into num from TEACHER where PULPIT in (select PULPIT from PULPIT where FACULTY = FCODE);
  return num;
end;

begin
  dbms_output.put_line(GET_NUM_TEACHERS('ЛХФ'));
end;



create or replace function GET_NUM_SUBJECTS(PCODE SUBJECT.PULPIT%TYPE) return number
is
  num number;
begin
  select count(*) into num from SUBJECT where PULPIT = PCODE;
  return num;
end;

begin
  dbms_output.put_line(GET_NUM_SUBJECTS('ИСиТ'));
end;



-- 5


create or replace package TEACHERS is
  procedure GET_TEACHERS(FCODE FACULTY.FACULTY%TYPE);
  procedure GET_SUBJECTS(PCODE SUBJECT.PULPIT%TYPE);
  function GET_NUM_TEACHERS(FCODE FACULTY.FACULTY%TYPE) return number;
  function GET_NUM_SUBJECTS(PCODE SUBJECT.PULPIT%TYPE) return number;
end TEACHERS;



--6

create or replace package body TEACHERS is
  procedure GET_TEACHERS(FCODE FACULTY.FACULTY%TYPE) is
  begin
    for i in (select * from TEACHER where PULPIT in (select PULPIT from PULPIT where FACULTY = FCODE))
      loop
        dbms_output.put_line(i.TEACHER_NAME);
      end loop;
  end;

  procedure GET_SUBJECTS(PCODE SUBJECT.PULPIT%TYPE) is
  begin
    for i in (select * from SUBJECT where PULPIT = PCODE)
      loop
        dbms_output.put_line(i.SUBJECT_NAME);
      end loop;
  end;

  function GET_NUM_TEACHERS(FCODE FACULTY.FACULTY%TYPE) return number
    is
    num number;
  begin
    select count(*) into num from TEACHER where PULPIT in (select PULPIT from PULPIT where FACULTY = FCODE);
    return num;
  end;

  function GET_NUM_SUBJECTS(PCODE SUBJECT.PULPIT%TYPE) return number
    is
    num number;
  begin
    select count(*) into num from SUBJECT where PULPIT = PCODE;
    return num;
  end;
end TEACHERS;



begin
  TEACHERS.GET_TEACHERS('ИДиП');
  dbms_output.put_line('========');
  TEACHERS.GET_SUBJECTS('ИСиТ');
  dbms_output.put_line('========');
  dbms_output.put_line(TEACHERS.GET_NUM_TEACHERS('ХТиТ'));
  dbms_output.put_line('========');
  dbms_output.put_line(TEACHERS.GET_NUM_SUBJECTS('ИСиТ'));
end;