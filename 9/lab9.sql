ALTER DATABASE open;

-- 1

DECLARE
  v_TEACHER_NAME TEACHER.TEACHER_NAME%TYPE;
BEGIN
  select TEACHER_NAME
  into v_TEACHER_NAME
  from TEACHER
  where TEACHER='СМЛВ';
  DBMS_OUTPUT.PUT_LINE('Имя преподавателя: '|| v_TEACHER_NAME);
END;
/

-- 2

DECLARE
  v_teacher_name TEACHER.TEACHER_NAME%TYPE;
BEGIN
  SELECT TEACHER_NAME
  INTO v_teacher_name
  FROM TEACHER
  WHERE TEACHER_NAME LIKE 'Л%';
  DBMS_OUTPUT.PUT_LINE(v_teacher_name);
EXCEPTION
  WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE('Код ошибки: ' || SQLCODE);
    DBMS_OUTPUT.PUT_LINE('Сообщение об ошибке: ' || SQLERRM);
END;
/

-- 3

DECLARE
  v_teacher_name TEACHER.TEACHER_NAME%TYPE;
BEGIN
  SELECT TEACHER_NAME
  INTO v_teacher_name
  FROM TEACHER
  WHERE TEACHER_NAME LIKE 'Б%';
  DBMS_OUTPUT.PUT_LINE(v_teacher_name);
EXCEPTION
  WHEN TOO_MANY_ROWS THEN
  DBMS_OUTPUT.PUT_LINE('Ошибка: ' || SQLCODE || ' ' || SQLERRM);
END;
/

select teacher_name from teacher;


-- 4



DECLARE
  v_teacher_name TEACHER.TEACHER_NAME%TYPE;
BEGIN

  BEGIN
    SELECT TEACHER_NAME INTO v_teacher_name FROM TEACHER WHERE TEACHER = 'СМЛВ';
    DBMS_OUTPUT.PUT_LINE('Имя преподавателя: ' || v_teacher_name);
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      DBMS_OUTPUT.PUT_LINE('Исключение: преподаватель не найден.');
  END;
  
  UPDATE TEACHER SET PULPIT = 'ИСиТ' WHERE TEACHER = 'СМЛВ';
  IF SQL%FOUND THEN
    DBMS_OUTPUT.PUT_LINE('Атрибут SQL%FOUND: Найдено и обновлено ' || SQL%ROWCOUNT || ' строк(а).');
  END IF;

  UPDATE TEACHER SET PULPIT = 'ИСиТ' WHERE TEACHER = 'qwerty';
  IF SQL%NOTFOUND THEN
    DBMS_OUTPUT.PUT_LINE('Атрибут SQL%NOTFOUND: Ни одной строки не было обновлено.');
  END IF;
  ROLLBACK;
END;
/

-- 5

DECLARE
  v_old_name TEACHER.TEACHER_NAME%TYPE;
BEGIN
  SELECT TEACHER_NAME INTO v_old_name FROM TEACHER WHERE TEACHER = 'АКНВЧ';
  DBMS_OUTPUT.PUT_LINE('Старое имя: ' || v_old_name);

  UPDATE TEACHER SET TEACHER_NAME = 'Акунович Станислав Иванович' WHERE TEACHER = 'АКНВЧ';
  COMMIT;
  DBMS_OUTPUT.PUT_LINE('Имя изменено и зафиксировано.');

  SELECT TEACHER_NAME INTO v_old_name FROM TEACHER WHERE TEACHER = 'АКНВЧ';
  DBMS_OUTPUT.PUT_LINE('Новое имя: ' || v_old_name);

  UPDATE TEACHER SET TEACHER_NAME = 'Старое Имя' WHERE TEACHER = 'АКНВЧ';
  ROLLBACK;
  DBMS_OUTPUT.PUT_LINE('Попытка изменения имени отменена.');
  
  SELECT TEACHER_NAME INTO v_old_name FROM TEACHER WHERE TEACHER = 'АКНВЧ';
  DBMS_OUTPUT.PUT_LINE('Имя после отката: ' || v_old_name);
END;
/


-- 6

select * from AUDITORIUM;

DECLARE
BEGIN
  UPDATE AUDITORIUM
  SET AUDITORIUM_CAPACITY = 'Аудитория'
  WHERE AUDITORIUM_CAPACITY = 90;
EXCEPTION
  WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE('Ошибка: ' || SQLCODE || ' ' || SQLERRM);
    ROLLBACK;
end;


-- 7 

BEGIN
  INSERT INTO FACULTY(FACULTY, FACULTY_NAME) VALUES ('ТЕСТ', 'Тестовый факультет');
  COMMIT;

  INSERT INTO FACULTY(FACULTY, FACULTY_NAME) VALUES ('ТЕСТ2', 'Еще один тестовый');
  ROLLBACK;

EXCEPTION
  WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE('Ошибка: ' || SQLCODE || ' ' || SQLERRM);
    ROLLBACK;
END;
/

select * from FACULTY;
delete from FACULTY where FACULTY = 'ТЕСТ';


-- 8 

BEGIN
  INSERT INTO FACULTY(FACULTY, FACULTY_NAME) VALUES ('ИДиП', 'qwertyu');
EXCEPTION
  WHEN DUP_VAL_ON_INDEX THEN
     DBMS_OUTPUT.PUT_LINE('Ошибка: ' || SQLCODE || ' ' || SQLERRM);
END;
/

-- 9


BEGIN
  
  INSERT INTO SUBJECT VALUES ('ТСТ', 'Тестовый предмет', 'ИСиТ');
  COMMIT;

  DELETE FROM SUBJECT WHERE SUBJECT = 'ТСТ';
  COMMIT;
  DBMS_OUTPUT.PUT_LINE('Предмет удален и изменения зафиксированы.');


  INSERT INTO SUBJECT VALUES ('ТСТ2', 'Тестовый предмет 2', 'ИСиТ');
  COMMIT;
  
  DELETE FROM SUBJECT WHERE SUBJECT = 'ТСТ2';
  ROLLBACK;
  DBMS_OUTPUT.PUT_LINE('Удаление второго предмета отменено.');
END;
/

select * from SUBJECT;
DELETE FROM SUBJECT WHERE SUBJECT = 'ТСТ2';

-- 10


BEGIN
  DELETE FROM PULPIT WHERE PULPIT = 'ИСиТ';
EXCEPTION
  WHEN OTHERS THEN
  DBMS_OUTPUT.PUT_LINE('Ошибка: ' || SQLCODE || ' ' || SQLERRM);
END;
/

-- 11

select * from TEACHER;

DECLARE
  v_TEACHER      TEACHER.TEACHER%TYPE;
  v_TEACHER_NAME TEACHER.TEACHER_NAME%TYPE;
  v_PULPIT       TEACHER.PULPIT%TYPE;
  CURSOR c_TEACHER IS
    SELECT TEACHER,
           TEACHER_NAME,
           PULPIT
    FROM TEACHER;
BEGIN
   OPEN c_TEACHER;

    LOOP
      FETCH c_TEACHER INTO v_TEACHER, v_TEACHER_NAME, v_PULPIT;
       EXIT WHEN c_teacher%NOTFOUND;
      DBMS_OUTPUT.PUT_LINE('TEACHER: ' || v_TEACHER || ', TEACHER_NAME: ' || v_TEACHER_NAME || ', PULPIT: ' ||
                           v_PULPIT);
    END LOOP;

    CLOSE c_TEACHER;
end;

-- 12


DECLARE
  v_SUBJECT SUBJECT%ROWTYPE;
  CURSOR c_SUBJECT IS
    SELECT *
    FROM SUBJECT;
BEGIN
  OPEN c_SUBJECT;
  WHILE TRUE
    LOOP
      FETCH c_SUBJECT INTO v_SUBJECT;
      EXIT WHEN c_SUBJECT%NOTFOUND;
      DBMS_OUTPUT.PUT_LINE('SUBJECT: ' || v_SUBJECT.SUBJECT || ', SUBJECT_NAME: ' || v_SUBJECT.SUBJECT_NAME ||
                           ', PULPIT: ' || v_SUBJECT.PULPIT);
    END LOOP;
end;


-- 13


DECLARE
  CURSOR pulpit_teacher_cursor IS
    SELECT p.PULPIT_NAME, t.TEACHER_NAME
    FROM PULPIT p
    JOIN TEACHER t ON p.PULPIT = t.PULPIT;
BEGIN
  FOR rec IN pulpit_teacher_cursor LOOP
    DBMS_OUTPUT.PUT_LINE('Кафедра: ' || RPAD(rec.PULPIT_NAME, 60) || ' Преподаватель: ' || rec.TEACHER_NAME);
  END LOOP;
END;
/

-- 14


SET SERVEROUTPUT ON;


DECLARE
  CURSOR auditorium_cursor(p_min NUMBER, p_max NUMBER) IS
    SELECT AUDITORIUM_NAME, AUDITORIUM_CAPACITY
    FROM AUDITORIUM
    WHERE AUDITORIUM_CAPACITY BETWEEN p_min AND p_max;
  aud_rec auditorium_cursor%ROWTYPE;
BEGIN
  DBMS_OUTPUT.PUT_LINE('----- Вместимость < 20 (LOOP) -----');
  OPEN auditorium_cursor(0, 19);
  LOOP
    FETCH auditorium_cursor INTO aud_rec;
    EXIT WHEN auditorium_cursor%NOTFOUND;
    DBMS_OUTPUT.PUT_LINE(aud_rec.AUDITORIUM_NAME || ': ' || aud_rec.AUDITORIUM_CAPACITY);
  END LOOP;
  CLOSE auditorium_cursor;

  DBMS_OUTPUT.PUT_LINE('----- 21-30 (WHILE) -----');
  OPEN auditorium_cursor(21, 30);
  FETCH auditorium_cursor INTO aud_rec;
  WHILE auditorium_cursor%FOUND LOOP
    DBMS_OUTPUT.PUT_LINE(aud_rec.AUDITORIUM_NAME || ': ' || aud_rec.AUDITORIUM_CAPACITY);
    FETCH auditorium_cursor INTO aud_rec;
  END LOOP;
  CLOSE auditorium_cursor;
  
  DBMS_OUTPUT.PUT_LINE('----- 31-60 (FOR) -----');
  FOR rec IN auditorium_cursor(31, 60) LOOP
    DBMS_OUTPUT.PUT_LINE(rec.AUDITORIUM_NAME || ': ' || rec.AUDITORIUM_CAPACITY);
  END LOOP;
  
   DBMS_OUTPUT.PUT_LINE('----- 61-80 (FOR) -----');
  FOR rec IN auditorium_cursor(61, 80) LOOP
    DBMS_OUTPUT.PUT_LINE(rec.AUDITORIUM_NAME || ': ' || rec.AUDITORIUM_CAPACITY);
  END LOOP;

  DBMS_OUTPUT.PUT_LINE('----- > 81 (FOR) -----');
  FOR rec IN auditorium_cursor(81, 1000) LOOP 
    DBMS_OUTPUT.PUT_LINE(rec.AUDITORIUM_NAME || ': ' || rec.AUDITORIUM_CAPACITY);
  END LOOP;
END;
/

-- 15


DECLARE
  auditorium_refcursor SYS_REFCURSOR;
  v_aud_name AUDITORIUM.AUDITORIUM_NAME%TYPE;
  v_capacity AUDITORIUM.AUDITORIUM_CAPACITY%TYPE;
  v_type     AUDITORIUM.AUDITORIUM_TYPE%TYPE := 'ЛК';
BEGIN
  OPEN auditorium_refcursor FOR
    SELECT AUDITORIUM_NAME, AUDITORIUM_CAPACITY
    FROM AUDITORIUM
    WHERE AUDITORIUM_TYPE = v_type;
  
  LOOP
    FETCH auditorium_refcursor INTO v_aud_name, v_capacity;
    EXIT WHEN auditorium_refcursor%NOTFOUND;
    DBMS_OUTPUT.PUT_LINE('Аудитория: ' || v_aud_name || ', Вместимость: ' || v_capacity);
  END LOOP;
  CLOSE auditorium_refcursor;
END;
/


-- 16

BEGIN

  FOR r_auditorium IN (
      SELECT AUDITORIUM, AUDITORIUM_NAME, AUDITORIUM_TYPE, AUDITORIUM_CAPACITY
      FROM AUDITORIUM
      WHERE AUDITORIUM_TYPE = (
          SELECT AUDITORIUM_TYPE 
          FROM AUDITORIUM 
          WHERE AUDITORIUM_NAME = '429-4'
      )
  )
  LOOP
     DBMS_OUTPUT.PUT_LINE(
         'Аудитория: ' || r_auditorium.AUDITORIUM ||
         ', Название: ' || r_auditorium.AUDITORIUM_NAME ||
         ', Тип: ' || r_auditorium.AUDITORIUM_TYPE ||
         ', Вместимость: ' || r_auditorium.AUDITORIUM_CAPACITY
      );
  END LOOP;

EXCEPTION
  WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE('Ошибка: ' || SQLCODE || ' ' || SQLERRM);
END;
/
-- 17

select * from AUDITORIUM;
rollback;

DECLARE
  CURSOR c_AUDITORIUM(p_min NUMBER, p_max NUMBER) IS
    SELECT *
    FROM AUDITORIUM
    WHERE AUDITORIUM_CAPACITY >= p_min
      and AUDITORIUM_CAPACITY <= p_max
      FOR UPDATE;
BEGIN
  FOR i IN c_AUDITORIUM(40, 80)
    LOOP
      UPDATE AUDITORIUM
      SET AUDITORIUM_CAPACITY = AUDITORIUM_CAPACITY * 0.9
      WHERE CURRENT OF c_AUDITORIUM;
    END LOOP;
END;
-- 18

select * from AUDITORIUM;
rollback;


DECLARE
  v_AUDITORIUM AUDITORIUM.AUDITORIUM%TYPE;
  CURSOR c_AUDITORIUM(p_min NUMBER, p_max NUMBER) IS
    SELECT AUDITORIUM
    FROM AUDITORIUM
    WHERE AUDITORIUM_CAPACITY >= p_min
      and AUDITORIUM_CAPACITY <= p_max
      FOR UPDATE;
BEGIN
  OPEN c_AUDITORIUM(0, 60); 
  
  FETCH c_AUDITORIUM INTO v_AUDITORIUM; 
  
  WHILE c_AUDITORIUM%FOUND LOOP
    DELETE
    FROM AUDITORIUM
    WHERE CURRENT OF c_AUDITORIUM;
    
    FETCH c_AUDITORIUM INTO v_AUDITORIUM; 
  END LOOP;

  CLOSE c_AUDITORIUM;
END;
/

-- 19

DECLARE
  v_rowid ROWID;
  v_name  TEACHER.TEACHER_NAME%TYPE;
BEGIN
  INSERT INTO TEACHER (TEACHER, TEACHER_NAME, PULPIT) 
  VALUES ('ДЛЯУДАЛ', 'Тест удаления', 'ИСиТ');
  
  SELECT ROWID INTO v_rowid FROM TEACHER WHERE TEACHER = 'ДЛЯУДАЛ';
  
  SELECT TEACHER_NAME INTO v_name FROM TEACHER WHERE ROWID = v_rowid;
  DBMS_OUTPUT.PUT_LINE('После вставки найден: ' || v_name);
  
  DELETE FROM TEACHER WHERE ROWID = v_rowid;
  DBMS_OUTPUT.PUT_LINE('Запись удалена по ROWID');
  
  SELECT TEACHER_NAME INTO v_name FROM TEACHER WHERE ROWID = v_rowid;
  
  
  ROLLBACK; 
EXCEPTION
  WHEN NO_DATA_FOUND THEN
    DBMS_OUTPUT.PUT_LINE('Данные не найдены');
    ROLLBACK;
  WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE('Неожиданная ошибка: ' || SQLERRM);
    ROLLBACK;
END;
/

-- 20

DECLARE
  v_TEACHER      TEACHER.TEACHER%TYPE;
  v_TEACHER_NAME TEACHER.TEACHER_NAME%TYPE;
  v_PULPIT       TEACHER.PULPIT%TYPE;
  CURSOR c_TEACHER IS
    SELECT TEACHER,
           TEACHER_NAME,
           PULPIT
    FROM TEACHER;
BEGIN
  OPEN c_TEACHER;
  LOOP
    FETCH c_TEACHER INTO v_TEACHER, v_TEACHER_NAME, v_PULPIT;
    EXIT WHEN c_TEACHER%NOTFOUND;
    DBMS_OUTPUT.PUT_LINE('TEACHER: ' || v_TEACHER || ', TEACHER_NAME: ' || v_TEACHER_NAME || ', PULPIT: ' ||
                         v_PULPIT);
    IF MOD(c_TEACHER%ROWCOUNT, 3) = 0 THEN
      DBMS_OUTPUT.PUT_LINE('-----------------');
    END IF;
  END LOOP;

  CLOSE c_TEACHER;
END;
/