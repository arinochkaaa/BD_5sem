show con_name;
 
alter PLUGGABLE DATABASE PDBORCL open;

-- 1 


ALTER TABLE TEACHER ADD (BIRTHDAY DATE, SALARY NUMBER(10,2));

ALTER TABLE TEACHER
DROP COLUMN BIRTHDAY;

ALTER TABLE TEACHER
DROP COLUMN SALARY;


UPDATE TEACHER SET BIRTHDAY = TO_DATE('15.05.1970', 'DD.MM.YYYY'), SALARY = 7500 WHERE TEACHER = 'СМЛВ';
UPDATE TEACHER SET BIRTHDAY = TO_DATE('20.03.1965', 'DD.MM.YYYY'), SALARY = 800 WHERE TEACHER = 'АКНВЧ';
UPDATE TEACHER SET BIRTHDAY = TO_DATE('01.01.1980', 'DD.MM.YYYY'), SALARY = 600 WHERE TEACHER = 'КЛСНВ';
UPDATE TEACHER SET BIRTHDAY = TO_DATE('10.07.1972', 'DD.MM.YYYY'), SALARY = 720 WHERE TEACHER = 'ГРМН';
UPDATE TEACHER SET BIRTHDAY = TO_DATE('25.11.1968', 'DD.MM.YYYY'), SALARY = 780 WHERE TEACHER = 'ЛЩНК';
UPDATE TEACHER SET BIRTHDAY = TO_DATE('03.09.1985', 'DD.MM.YYYY'), SALARY = 650 WHERE TEACHER = 'БРКВЧ';
UPDATE TEACHER SET BIRTHDAY = TO_DATE('12.12.1975', 'DD.MM.YYYY'), SALARY = 700 WHERE TEACHER = 'ДДК';
UPDATE TEACHER SET BIRTHDAY = TO_DATE('28.02.1960', 'DD.MM.YYYY'), SALARY = 850 WHERE TEACHER = 'КБЛ';
UPDATE TEACHER SET BIRTHDAY = TO_DATE('17.06.1978', 'DD.MM.YYYY'), SALARY = 680 WHERE TEACHER = 'УРБ';
UPDATE TEACHER SET BIRTHDAY = TO_DATE('08.04.1982', 'DD.MM.YYYY'), SALARY = 620 WHERE TEACHER = 'РМНК';
UPDATE TEACHER SET BIRTHDAY = TO_DATE('09.10.1971', 'DD.MM.YYYY'), SALARY = 730 WHERE TEACHER = 'ПСТВЛВ';
UPDATE TEACHER SET BIRTHDAY = TO_DATE('05.08.1973', 'DD.MM.YYYY'), SALARY = 690 WHERE TEACHER = 'ГРН';
UPDATE TEACHER SET BIRTHDAY = TO_DATE('22.01.1988', 'DD.MM.YYYY'), SALARY = 580 WHERE TEACHER = 'ЖЛК';
UPDATE TEACHER SET BIRTHDAY = TO_DATE('14.03.1967', 'DD.MM.YYYY'), SALARY = 790 WHERE TEACHER = 'БРТШВЧ';
UPDATE TEACHER SET BIRTHDAY = TO_DATE('19.09.1959', 'DD.MM.YYYY'), SALARY = 820 WHERE TEACHER = 'ЮДНКВ';
UPDATE TEACHER SET BIRTHDAY = TO_DATE('06.02.1970', 'DD.MM.YYYY'), SALARY = 710 WHERE TEACHER = 'БРНВСК';
UPDATE TEACHER SET BIRTHDAY = TO_DATE('11.04.1963', 'DD.MM.YYYY'), SALARY = 760 WHERE TEACHER = 'НВРВ';
UPDATE TEACHER SET BIRTHDAY = TO_DATE('23.07.1981', 'DD.MM.YYYY'), SALARY = 630 WHERE TEACHER = 'РВКЧ';
UPDATE TEACHER SET BIRTHDAY = TO_DATE('04.10.1976', 'DD.MM.YYYY'), SALARY = 670 WHERE TEACHER = 'ДМДК';
UPDATE TEACHER SET BIRTHDAY = TO_DATE('29.05.1966', 'DD.MM.YYYY'), SALARY = 770 WHERE TEACHER = 'МШКВСК';
UPDATE TEACHER SET BIRTHDAY = TO_DATE('18.08.1974', 'DD.MM.YYYY'), SALARY = 700 WHERE TEACHER = 'ЛБХ';
UPDATE TEACHER SET BIRTHDAY = TO_DATE('21.06.1969', 'DD.MM.YYYY'), SALARY = 740 WHERE TEACHER = 'ЗВГЦВ';
UPDATE TEACHER SET BIRTHDAY = TO_DATE('07.11.1955', 'DD.MM.YYYY'), SALARY = 900 WHERE TEACHER = 'БЗБРДВ';
UPDATE TEACHER SET BIRTHDAY = TO_DATE('24.12.1977', 'DD.MM.YYYY'), SALARY = 660 WHERE TEACHER = 'ПРКПЧК';
UPDATE TEACHER SET BIRTHDAY = TO_DATE('16.03.1964', 'DD.MM.YYYY'), SALARY = 780 WHERE TEACHER = 'НСКВЦ';
UPDATE TEACHER SET BIRTHDAY = TO_DATE('30.01.1979', 'DD.MM.YYYY'), SALARY = 640 WHERE TEACHER = 'МХВ';
UPDATE TEACHER SET BIRTHDAY = TO_DATE('13.04.1958', 'DD.MM.YYYY'), SALARY = 880 WHERE TEACHER = 'ЕЩНК';
UPDATE TEACHER SET BIRTHDAY = TO_DATE('26.09.1961', 'DD.MM.YYYY'), SALARY = 810 WHERE TEACHER = 'ЖРСК';
  
select * from TEACHER;




-- 2

SELECT
    SUBSTR(TEACHER_NAME, 1, INSTR(TEACHER_NAME, ' ') - 1) || ' ' ||
    SUBSTR(TEACHER_NAME, INSTR(TEACHER_NAME, ' ', 1, 1) + 1, 1) || '.' ||
    SUBSTR(TEACHER_NAME, INSTR(TEACHER_NAME, ' ', 1, 2) + 1, 1) || '.' AS FIO
FROM TEACHER
WHERE TEACHER_NAME IS NOT NULL;


-- 3

SELECT TEACHER_NAME, BIRTHDAY FROM TEACHER
WHERE TO_CHAR(BIRTHDAY, 'D') = '1';

Select * from TEACHER;

-- 4

CREATE OR REPLACE VIEW TEACHERS_NEXT_MONTH_BIRTHDAYS AS
SELECT
    TEACHER_NAME,
    BIRTHDAY,
    P.PULPIT_NAME,
    F.FACULTY_NAME
FROM
    TEACHER T
JOIN
    PULPIT P ON T.PULPIT = P.PULPIT
JOIN
    FACULTY F ON P.FACULTY = F.FACULTY
WHERE
    TO_CHAR(BIRTHDAY, 'MM') = TO_CHAR(ADD_MONTHS(SYSDATE, 1), 'MM');



SELECT * FROM TEACHERS_NEXT_MONTH_BIRTHDAYS;



-- 5

CREATE OR REPLACE VIEW TEACHERS_BIRTHDAYS_BY_MONTH AS
SELECT
    TO_CHAR(BIRTHDAY, 'MM') AS MONTH_NUMBER,
    TO_CHAR(BIRTHDAY, 'MONTH', 'NLS_DATE_LANGUAGE=RUSSIAN') AS MONTH_NAME,
    COUNT(*) AS NUMBER_OF_TEACHERS
FROM
    TEACHER
WHERE
    BIRTHDAY IS NOT NULL
GROUP BY
    TO_CHAR(BIRTHDAY, 'MM'),
    TO_CHAR(BIRTHDAY, 'MONTH', 'NLS_DATE_LANGUAGE=RUSSIAN')
ORDER BY
    MONTH_NUMBER;


SELECT * FROM TEACHERS_BIRTHDAYS_BY_MONTH;


-- 6

declare
  cursor c1 is
    select TEACHER_NAME as teacher_name,
           to_char(BIRTHDAY, 'DD.MM.YYYY')   as birthday
    from TEACHER
    where MOD((to_number(to_char(sysdate, 'YYYY')) - to_number(to_char(BIRTHDAY, 'YYYY')) + 1), 5) = 0;
begin
  for i in c1
    loop
      dbms_output.put_line(i.teacher_name || ' ' || i.birthday);
    end loop;
end;


-- 7

DECLARE
  CURSOR c_salary IS
    SELECT 
        F.FACULTY,
        P.PULPIT,
        FLOOR(AVG(T.SALARY)) as AVG_SAL
    FROM TEACHER T
    JOIN PULPIT P ON T.PULPIT = P.PULPIT
    JOIN FACULTY F ON P.FACULTY = F.FACULTY
    GROUP BY ROLLUP(F.FACULTY, P.PULPIT);
BEGIN
  FOR r IN c_salary LOOP
    IF r.FACULTY IS NOT NULL AND r.PULPIT IS NOT NULL THEN
      DBMS_OUTPUT.PUT_LINE('Факультет: ' || r.FACULTY || ' | Кафедра: ' || r.PULPIT || ' | Средняя ЗП: ' || r.AVG_SAL);
    ELSIF r.FACULTY IS NOT NULL AND r.PULPIT IS NULL THEN
      DBMS_OUTPUT.PUT_LINE('Итого по факультету ' || r.FACULTY || ': ' || r.AVG_SAL);
    ELSE
      DBMS_OUTPUT.PUT_LINE('======= ОБЩИЙ ИТОГ: ' || r.AVG_SAL);
    END IF;
  END LOOP;
END;
/


-- 8

DECLARE

    TYPE Address_Type IS RECORD (
        Street      VARCHAR2(100),
        City        VARCHAR2(50),
        Postal_Code VARCHAR2(10)
    );

    TYPE Teacher_Info_Type IS RECORD (
        Teacher_ID   TEACHER.TEACHER%TYPE,
        Full_Name    TEACHER.TEACHER_NAME%TYPE,
        Birth_Date   TEACHER.BIRTHDAY%TYPE,
        Current_Salary TEACHER.SALARY%TYPE,
        Pulpit_Name  PULPIT.PULPIT_NAME%TYPE,
        Faculty_Name FACULTY.FACULTY_NAME%TYPE,
        Teacher_Address Address_Type 
    );

    v_teacher_rec Teacher_Info_Type;
    v_another_teacher_rec Teacher_Info_Type; 
BEGIN

    SELECT
        T.TEACHER,
        T.TEACHER_NAME,
        T.BIRTHDAY,
        T.SALARY,
        P.PULPIT_NAME,
        F.FACULTY_NAME
    INTO
        v_teacher_rec.Teacher_ID,
        v_teacher_rec.Full_Name,
        v_teacher_rec.Birth_Date,
        v_teacher_rec.Current_Salary,
        v_teacher_rec.Pulpit_Name,
        v_teacher_rec.Faculty_Name
    FROM
        TEACHER T
    JOIN
        PULPIT P ON T.PULPIT = P.PULPIT
    JOIN
        FACULTY F ON P.FACULTY = F.FACULTY
    WHERE
        T.TEACHER = 'СМЛВ'; 

    v_teacher_rec.Teacher_Address.Street := 'Ул. Ленина, 10';
    v_teacher_rec.Teacher_Address.City := 'Минск';
    v_teacher_rec.Teacher_Address.Postal_Code := '220000';

    DBMS_OUTPUT.PUT_LINE('  ID: ' || v_teacher_rec.Teacher_ID);
    DBMS_OUTPUT.PUT_LINE('  ФИО: ' || v_teacher_rec.Full_Name);
    DBMS_OUTPUT.PUT_LINE('  Дата рождения: ' || TO_CHAR(v_teacher_rec.Birth_Date, 'DD.MM.YYYY'));
    DBMS_OUTPUT.PUT_LINE('  Зарплата: ' || v_teacher_rec.Current_Salary);
    DBMS_OUTPUT.PUT_LINE('  Кафедра: ' || v_teacher_rec.Pulpit_Name);
    DBMS_OUTPUT.PUT_LINE('  Факультет: ' || v_teacher_rec.Faculty_Name);
    DBMS_OUTPUT.PUT_LINE('  Адрес: ' || v_teacher_rec.Teacher_Address.Street || ', ' ||
                         v_teacher_rec.Teacher_Address.City || ', ' ||
                         v_teacher_rec.Teacher_Address.Postal_Code);
    DBMS_OUTPUT.NEW_LINE;

    v_another_teacher_rec := v_teacher_rec;

    DBMS_OUTPUT.PUT_LINE('Данные преподавателя после присвоения:');
    DBMS_OUTPUT.PUT_LINE('  ID: ' || v_another_teacher_rec.Teacher_ID);
    DBMS_OUTPUT.PUT_LINE('  ФИО: ' || v_another_teacher_rec.Full_Name);
    DBMS_OUTPUT.PUT_LINE('  Дата рождения: ' || TO_CHAR(v_another_teacher_rec.Birth_Date, 'DD.MM.YYYY'));
    DBMS_OUTPUT.PUT_LINE('  Зарплата: ' || v_another_teacher_rec.Current_Salary);
    DBMS_OUTPUT.PUT_LINE('  Кафедра: ' || v_another_teacher_rec.Pulpit_Name);
    DBMS_OUTPUT.PUT_LINE('  Факультет: ' || v_another_teacher_rec.Faculty_Name);
    DBMS_OUTPUT.PUT_LINE('  Адрес: ' || v_another_teacher_rec.Teacher_Address.Street || ', ' ||
                         v_another_teacher_rec.Teacher_Address.City || ', ' ||
                         v_another_teacher_rec.Teacher_Address.Postal_Code);
    DBMS_OUTPUT.NEW_LINE;


    v_teacher_rec.Current_Salary := 90000;

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        DBMS_OUTPUT.PUT_LINE('Преподаватель не найден.');
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Ошибка: ' || SQLERRM);
END;
/