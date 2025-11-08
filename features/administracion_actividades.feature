# language: es
@wip
Característica: Administración de actividades
  Escenario: US1.1 - Creación exitosa de una actividad
    Dado que ingreso el nombre "Tenis", participantes 2, precio 1000.0
    Cuando creo la actividad
    Entonces la actividad se registra exitosamente
