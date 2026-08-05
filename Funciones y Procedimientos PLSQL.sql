PROMPT ====Conectar con bases1===========
conn bases1/bases123@FREEPDB1

SET FEEDBACK ON
SET PAGESIZE 50
SET LINESIZE 150
SET TRIMSPOOL ON
SET SERVEROUTPUT ON SIZE UNLIMITED

prompt ============================================
prompt Tarea No 03
prompt ============================================
prompt Keneth Andrey Jara Herrera
prompt ============================================
prompt ...
prompt ...

drop table empleados cascade constraints;

create table empleados (id number not null, nombre varchar2(50) not null, salario number(10,2) not null);

alter table empleados add constraint empleados_pk primary key (id);

insert into empleados values (100, 'Ana', 4000); 
insert into empleados values (101, 'Pedro', 3000); 
insert into empleados values (102, 'June', 7000);
insert into empleados values (103, 'Ariel', 9000);
insert into empleados values(104, 'Bob', 7000); 
commit;

prompt ============================================
prompt fun_suma_salarios
prompt ============================================
create or replace function fun_suma_salarios(
  Pid1 number,
  Pid2 number
) return number is
  cursor C_Calcular is
    select salario salario2
    from   empleados
    where  id <> Pid1
    union
    select salario salario2
    from   empleados
    where  id <> Pid2;
  VResultado number := 0;
begin
  for x in C_Calcular loop
    VResultado := VResultado + x.salario2;
  end loop;
  return VResultado;
end fun_suma_salarios;
/
show error

prompt ===Pruebas fun_suma_salarios===
select fun_suma_salarios(102, 101) resultado from dual;
select fun_suma_salarios(100, 102) resultado from dual;
select fun_suma_salarios(103, 104) resultado from dual;
select fun_suma_salarios(104, 103) resultado from dual;
select fun_suma_salarios(-101,-102) resultado from dual;
select fun_suma_salarios(101, 101) resultado from dual;
select fun_suma_salarios(-101, 101) resultado from dual;
select fun_suma_salarios(102, 100) resultado from dual;
select fun_suma_salarios(99,   99) resultado from dual;
select fun_suma_salarios(103, 102) resultado from dual;

prompt ============================================
prompt fun_verifica_salario
prompt ============================================
create or replace function fun_verifica_salario(
  Pid number
) return varchar2 is
  VSalario  number(10,2);
  VResultado varchar2(20);
begin
  select salario
  into   VSalario
  from   empleados
  where  id = Pid;

  if    VSalario >= 8000 then
    VResultado := 'Alto';
  elsif VSalario >= 5000 then
    VResultado := 'Medio';
  else
    VResultado := 'Bajo';
  end if;

  return VResultado;

exception
  when no_data_found then
    return 'No existe';
  when others then
    return 'Error';
end fun_verifica_salario;
/
show error

prompt ===Pruebas fun_verifica_salario===
select fun_verifica_salario(100) resultado from dual;
select fun_verifica_salario(102) resultado from dual;
select fun_verifica_salario(103) resultado from dual;
select fun_verifica_salario(999) resultado from dual;

prompt ============================================
prompt fun_maximo_salario
prompt ============================================
create or replace function fun_maximo_salario
return number is
  cursor C_Empleados is
    select salario
    from   empleados
    order by salario desc;
  VMaximo  number(10,2) := 0;
  VSalario number(10,2);
begin
  for rec in C_Empleados loop
    if rec.salario > VMaximo then
      VMaximo := rec.salario;
    end if;
  end loop;
  return VMaximo;
end fun_maximo_salario;
/
show error

prompt ===Prueba fun_maximo_salario===
select fun_maximo_salario() resultado from dual;

prompt ============================================
prompt prc_aumento_salario
prompt ============================================
create or replace procedure prc_aumento_salario(
  Pid         number,
  Pporcentaje number
) is
  VNombre  varchar2(50);
  VSalario number(10,2);
begin
  select nombre, salario
  into   VNombre, VSalario
  from   empleados
  where  id = Pid;

  update empleados
  set    salario = salario + (salario * Pporcentaje / 100)
  where  id = Pid;
  commit;

  dbms_output.put_line(
    'Empleado: ' || VNombre ||
    ' | Salario anterior: ' || VSalario ||
    ' | Nuevo salario: ' || (VSalario + VSalario * Pporcentaje / 100)
  );

exception
  when no_data_found then
    dbms_output.put_line('Error: No existe el empleado ' || Pid);
  when others then
    dbms_output.put_line('Error general: ' || sqlerrm);
end prc_aumento_salario;
/
show error

prompt ===Pruebas prc_aumento_salario===
select * from empleados order by id;
execute prc_aumento_salario(101, 10);
execute prc_aumento_salario(103, 5);
execute prc_aumento_salario(999, 10);
select * from empleados order by id;

prompt ============================================
prompt prc_eliminar_empleado
prompt ============================================
create or replace procedure prc_eliminar_empleado(
  Pid number
) is
  VNombre varchar2(50);
begin
  select nombre
  into   VNombre
  from   empleados
  where  id = Pid;

  delete from empleados
  where  id = Pid;
  commit;

  dbms_output.put_line('OK: Empleado ' || VNombre || ' eliminado.');

exception
  when no_data_found then
    dbms_output.put_line('Error: No existe el empleado ' || Pid);
  when others then
    dbms_output.put_line('Error general: ' || sqlerrm);
end prc_eliminar_empleado;
/
show error

prompt ===Pruebas prc_eliminar_empleado===
select * from empleados order by id;
execute prc_eliminar_empleado(104);
execute prc_eliminar_empleado(999);
select * from empleados order by id;

prompt ============================================
prompt prc_reporte_salarios
prompt ============================================
create or replace procedure prc_reporte_salarios(
  Pmin number,
  Pmax number
) is
  cursor C_Rango is
    select id, nombre, salario
    from   empleados
    where  salario >= Pmin
    and    salario <= Pmax
    and    id not in (100, 999)
    order  by salario desc;
  VTotal  number(10,2) := 0;
  VCant   number       := 0;
begin
  dbms_output.put_line('== Empleados con salario entre ' || Pmin || ' y ' || Pmax || ' ==');

  for rec in C_Rango loop
    VTotal := VTotal + rec.salario;
    VCant  := VCant + 1;
    dbms_output.put_line(
      'ID: ' || rec.id ||
      ' | Nombre: ' || upper(rec.nombre) ||
      ' | Salario: ' || rec.salario ||
      ' | Nivel: ' || fun_verifica_salario(rec.id)
    );
  end loop;

  if VCant = 0 then
    dbms_output.put_line('Sin resultados en ese rango.');
  elsif VCant = 1 then
    dbms_output.put_line('Total: ' || VTotal || ' (1 empleado)');
  else
    dbms_output.put_line(
      'Total: ' || VTotal ||
      ' | Promedio: ' || round(VTotal / VCant, 2) ||
      ' | Cantidad: ' || VCant
    );
  end if;

exception
  when others then
    dbms_output.put_line('Error general: ' || sqlerrm);
end prc_reporte_salarios;
/
show error

prompt ===Pruebas prc_reporte_salarios===
execute prc_reporte_salarios(3000, 9000);
execute prc_reporte_salarios(5000, 9000);
execute prc_reporte_salarios(1000, 2000);

prompt ============================================
prompt prc_estadisticas_salarios
prompt ============================================
create or replace procedure prc_estadisticas_salarios is
  VCount  number;
  VSum    number(10,2);
  VAvg    number(10,2);
  VMax    number(10,2);
  VMin    number(10,2);
begin
  select count(*), sum(salario), avg(salario), max(salario), min(salario)
  into   VCount, VSum, VAvg, VMax, VMin
  from   empleados;

  dbms_output.put_line('== ' || upper('resumen de salarios') || ' ==');
  dbms_output.put_line('Cantidad : ' || VCount);
  dbms_output.put_line('Total    : ' || VSum);
  dbms_output.put_line('Promedio : ' || round(VAvg, 2));
  dbms_output.put_line('Maximo   : ' || VMax || ' (' || fun_verifica_salario(fun_maximo_salario()) || ')');
  dbms_output.put_line('Minimo   : ' || VMin);
  dbms_output.put_line('Tabla    : ' || lower('EMPLEADOS'));

exception
  when others then
    dbms_output.put_line('Error general: ' || sqlerrm);
end prc_estadisticas_salarios;
/
show error

prompt ===Prueba prc_estadisticas_salarios===
execute prc_estadisticas_salarios;

prompt ============================================
prompt fun_resumen_emp
prompt ============================================
create or replace function fun_resumen_emp(
  Pmin number,
  Pmax number
) return number is
  VCant number;
begin
  select count(*)
  into   VCant
  from   empleados
  where  salario < Pmin
  or     salario > Pmax;
  return VCant;
end fun_resumen_emp;
/
show error

prompt ===Pruebas fun_resumen_emp===
select fun_resumen_emp(4000, 8000) resultado from dual;
select fun_resumen_emp(3500, 7000) resultado from dual;
select fun_resumen_emp(1000, 9999) resultado from dual;

PROMPT ====fin Tarea 03===========


PROMPT ===================================================
PROMPT ===================================================
PROMPT ***************TAREA 04 INICIA ACA ****************
PROMPT ===================================================
PROMPT ===================================================

drop table empleados cascade constraints;

create table empleados (
  id      number          not null,
  nombre  varchar2(50)    not null,
  salario number(10,2)    not null
);

alter table empleados add constraint empleados_pk primary key (id);

insert into empleados values (100, 'Ana',   4000);
insert into empleados values (101, 'Pedro', 3000);
insert into empleados values (102, 'June',  7000);
insert into empleados values (103, 'Ariel', 9000);
insert into empleados values (104, 'Bob',   7000);
commit;

PROMPT ============================================
PROMPT 1. prc_insertar_empleado
PROMPT ============================================
create or replace procedure prc_insertar_empleado(
  Pid     number,
  Pnombre varchar2,
  Psalario number
) is
begin
  insert into empleados (id, nombre, salario)
  values (Pid, Pnombre, Psalario);
  commit;
end prc_insertar_empleado;
/
show error

prompt ===Pruebas prc_insertar_empleado===
select * from empleados order by id;
execute prc_insertar_empleado(105, 'Luna', 5500);
execute prc_insertar_empleado(106, 'Tomas', 8200);
select * from empleados order by id;

PROMPT ============================================
PROMPT 2. fun_promedio_salarios
PROMPT ============================================
create or replace function fun_promedio_salarios
return number is
  VPromedio number(10,2);
begin
  select avg(salario)
  into   VPromedio
  from   empleados;
  return VPromedio;
end fun_promedio_salarios;
/
show error

prompt ===Pruebas fun_promedio_salarios===
select fun_promedio_salarios() resultado from dual;

PROMPT ============================================
PROMPT 3. prc_mostrar_empleado
PROMPT ============================================
create or replace procedure prc_mostrar_empleado(
  Pid number
) is
  VNombre  varchar2(50);
  VSalario number(10,2);
begin
  select nombre, salario
  into   VNombre, VSalario
  from   empleados
  where  id = Pid;

  dbms_output.put_line(VNombre || ' gana ' || VSalario);
end prc_mostrar_empleado;
/
show error

prompt ===Pruebas prc_mostrar_empleado===
execute prc_mostrar_empleado(100);
execute prc_mostrar_empleado(102);
execute prc_mostrar_empleado(103);

PROMPT ============================================
PROMPT 4. fun_suma_dos_empleados
PROMPT ============================================
create or replace function fun_suma_dos_empleados(
  Pid1 number,
  Pid2 number
) return number is
  cursor C_Empleados is
    select id, salario
    from   empleados
    where  id = Pid1
    union
    select id, salario
    from   empleados
    where  id = Pid2;
  VTotal number := 0;
begin
  for rec in C_Empleados loop
    VTotal := VTotal + rec.salario;
  end loop;
  return VTotal;
end fun_suma_dos_empleados;
/
show error

prompt ===Pruebas fun_suma_dos_empleados===
select fun_suma_dos_empleados(102, 104) resultado from dual;
select fun_suma_dos_empleados(100, 101) resultado from dual;
select fun_suma_dos_empleados(103, 102) resultado from dual;
select fun_suma_dos_empleados(101, 101) resultado from dual;

PROMPT ============================================
PROMPT 5. fun_salario_por_posicion
PROMPT ============================================
create or replace function fun_salario_por_posicion(
  Pposicion number
) return number is
  cursor C_Empleados is
    select salario
    from   empleados
    order  by id desc;
  VContador number := 0;
begin
  for rec in C_Empleados loop
    VContador := VContador + 1;
    if VContador = Pposicion then
      return rec.salario;
    end if;
  end loop;
  return 0;
end fun_salario_por_posicion;
/
show error

prompt ===Pruebas fun_salario_por_posicion===
select * from empleados order by id desc;
select fun_salario_por_posicion(1) resultado from dual;
select fun_salario_por_posicion(2) resultado from dual;
select fun_salario_por_posicion(3) resultado from dual;
select fun_salario_por_posicion(4) resultado from dual;
select fun_salario_por_posicion(5) resultado from dual;
select fun_salario_por_posicion(99) resultado from dual;

PROMPT ============================================
PROMPT Extra. fun_invertir
PROMPT ============================================
create or replace function fun_invertir(
  Ptexto varchar2
) return varchar2 is
begin
  if Ptexto = upper(Ptexto) then
    return lower(Ptexto);
  elsif Ptexto = lower(Ptexto) then
    return upper(Ptexto);
  else
    return Ptexto;
  end if;
end fun_invertir;
/
show error

prompt ===Pruebas fun_invertir===
select fun_invertir('JUAN')   dato from dual;
select fun_invertir('ana')    dato from dual;
select fun_invertir('Juan')   dato from dual;
select fun_invertir('ANa')    dato from dual;
select fun_invertir('ORACLE') dato from dual;
select fun_invertir('oracle') dato from dual;
select fun_invertir('Oracle') dato from dual;

PROMPT ===================================================

prompt ============================================
prompt Keneth Andrey Jara Herrera
prompt ============================================

PROMPT ====fin===========
EXIT
