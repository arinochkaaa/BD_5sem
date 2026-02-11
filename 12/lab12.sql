-- 1
drop table products cascade constraints;


create table products
(
    product_id number primary key,
    product_name varchar2(100) not null,
    price number(10,2),
    stock_count number(5)
);

-- 2
insert into products (product_id, product_name, price, stock_count) values (101, 'помидоры', 799.99, 150);
insert into products (product_id, product_name, price, stock_count) values (102, 'яблоки', 45.50, 300);
insert into products (product_id, product_name, price, stock_count) values (103, 'ананасы', 120.00, 100);
insert into products (product_id, product_name, price, stock_count) values (104, 'бекон', 60.00, 250);
insert into products (product_id, product_name, price, stock_count) values (105, 'кит кат', 15.99, 500);
insert into products (product_id, product_name, price, stock_count) values (106, 'баунти', 35.00, 180);
insert into products (product_id, product_name, price, stock_count) values (107, 'чипсы', 199.99, 90);
insert into products (product_id, product_name, price, stock_count) values (108, 'огурцы', 70.00, 120);
insert into products (product_id, product_name, price, stock_count) values (109, 'соевый соус', 180.00, 75);
insert into products (product_id, product_name, price, stock_count) values (110, 'сосиски', 250.00, 200);

commit;


set serveroutput on;

-- 3
drop trigger products_before_trigger;


create or replace trigger products_before_trigger
before insert or delete or update on products
declare
begin
    dbms_output.put_line('products_before_trigger');
end;
/



insert into products (product_id, product_name, price, stock_count) values (111, 'хлеб', 12.00, 100);
delete from products where product_id = 111;
commit;

-- 5-6
drop trigger products_before_row_trigger;


create or replace trigger products_before_row_trigger
before insert or delete or update on products
for each row
declare
begin
    dbms_output.put_line('products_before_row_trigger');
    if inserting then
        dbms_output.put_line('inserting');
    elsif updating then
        dbms_output.put_line('updating');
    elsif deleting then
        dbms_output.put_line('deleting');
    end if;
end;
/



update products set product_name = product_name where 0 = 0;

insert into products (product_id, product_name, price, stock_count) values (112, 'клубника', 12.00, 100);
delete from products where product_id = 112;
commit;

-- 7
drop trigger products_after_trigger;


create or replace trigger products_after_trigger
after insert or delete or update on products
declare
begin
    dbms_output.put_line('products_after_trigger');
end;
/



insert into products (product_id, product_name, price, stock_count) values (113, 'молоко', 12.00, 100);
delete from products where product_id = 113;
commit;

-- 8
drop trigger products_after_row_trigger;

create or replace trigger products_after_row_trigger
after insert or delete or update on products
for each row
declare
begin
    dbms_output.put_line('products_after_row_trigger');
    if inserting then
        dbms_output.put_line('inserting');
    elsif updating then
        dbms_output.put_line('updating');
    elsif deleting then
        dbms_output.put_line('deleting');
    end if;
end;
/


update products set product_name = product_name where 0 = 0;

insert into products (product_id, product_name, price, stock_count) values (114, 'кефир', 12.00, 100);
delete from products where product_id = 114;
commit;

-- 9
drop table audit_log;


create table audit_log (
    operationdate date,
    operationtype varchar2(50),
    triggername varchar2(50),
    data_info varchar2(4000) 
);

-- 10


create or replace trigger products_before_trigger
before insert or delete or update on products
declare
    v_type varchar2(20);
begin
    if inserting then v_type := 'insert';
    elsif updating then v_type := 'update';
    elsif deleting then v_type := 'delete';
    end if;

    dbms_output.put_line('products_before_trigger');
    
    insert into audit_log (operationdate, operationtype, triggername, data_info)
    values (sysdate, v_type, 'products_before_trigger', 'statement started');
end;
/


create or replace trigger products_before_row_trigger
before insert or delete or update on products
for each row
declare
    v_type varchar2(20);
    v_data varchar2(4000);
begin
    if inserting then 
        v_type := 'insert';
        v_data := 'new id: ' || :new.product_id || ', name: ' || :new.product_name;
    elsif updating then 
        v_type := 'update';
        v_data := 'old name: ' || :old.product_name || ' -> new name: ' || :new.product_name;
    elsif deleting then 
        v_type := 'delete';
        v_data := 'deleted id: ' || :old.product_id;
    end if;

    dbms_output.put_line('products_before_row_trigger');

    insert into audit_log (operationdate, operationtype, triggername, data_info)
    values (sysdate, v_type, 'products_before_row_trigger', v_data);
end;
/


create or replace trigger products_after_trigger
after insert or delete or update on products
declare
    v_type varchar2(20);
begin
    if inserting then v_type := 'insert';
    elsif updating then v_type := 'update';
    elsif deleting then v_type := 'delete';
    end if;

    dbms_output.put_line('products_after_trigger');

    insert into audit_log (operationdate, operationtype, triggername, data_info)
    values (sysdate, v_type, 'products_after_trigger', 'statement finished');
end;
/


create or replace trigger products_after_row_trigger
after insert or delete or update on products
for each row
declare
    v_type varchar2(20);
    v_data varchar2(4000);
begin
    if inserting then 
        v_type := 'insert';
        v_data := 'inserted id: ' || :new.product_id;
    elsif updating then 
        v_type := 'update';
        v_data := 'updated id: ' || :new.product_id;
    elsif deleting then 
        v_type := 'delete';
        v_data := 'deleted id: ' || :old.product_id;
    end if;

    dbms_output.put_line('products_after_row_trigger');

    insert into audit_log (operationdate, operationtype, triggername, data_info)
    values (sysdate, v_type, 'products_after_row_trigger', v_data);
end;
/

-- 11
begin
    dbms_output.put_line('=== нарушение pk ===');
    insert into products (product_id, product_name, price, stock_count) 
    values (101, 'дубликат', 999, 10);
exception
    when others then
        dbms_output.put_line('ошибка: ' || sqlerrm);
end;
/

select * from audit_log order by operationdate desc;

-- 12
drop trigger prevent_drop_products;

create or replace trigger prevent_drop_products
before drop on schema
begin
    if ora_dict_obj_name = 'PRODUCTS' then
        raise_application_error(-20000, 'удаление таблицы products запрещено!!!!!!!!!!!');
    end if;
end;
/


-- drop table products;

-- 13
drop table audit_log;


select trigger_name, status from user_triggers where table_name = 'PRODUCTS';


create table audit_log (
    operationdate date,
    operationtype varchar2(50),
    triggername varchar2(50),
    data_info varchar2(4000) 
);

-- 14
drop view products_view;
create or replace view products_view as
select product_id, product_name, price from products;


drop trigger trg_view_insert;
create or replace trigger trg_view_insert
instead of insert on products_view
for each row
begin
    dbms_output.put_line('сработал instead of триггер');
    insert into products (product_id, product_name, price, stock_count)
    values (:new.product_id, :new.product_name, :new.price, 0);
end;
/


delete from products where product_id = 200;
insert into products_view (product_id, product_name, price) 
values (200, 'виртуальный товар', 99.99);

select * from products where product_id = 200;

-- 15
dbms_output.put_line('=== порядок выполнения триггеров ===');
delete from audit_log;

update products set price = price + 1 where product_id = 101;
commit;

select * from audit_log order by operationdate;