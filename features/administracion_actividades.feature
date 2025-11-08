# language: es

Característica: Administración de actividades
  Escenario: US1.1 - Creación exitosa de una actividad
    Dado que ingreso el nombre "Tenis", participantes 2, precio 1000.0
    Cuando creo la actividad
    Entonces la actividad se registra exitosamente
  @wip  
  Escenario: US1.2 - Consulta de Actividades Creadas 
    Dado que existe una actividad "Tenis" de 2 participantes y precio 1000.0 
    Y que existe una actividad "Fútbol 5" de 10 participantes y precio 2500.0 
    Cuando consulto las actividades 
    Entonces obtengo la actividad "Tenis" de 2 participantes y precio 1000.0 
    Y obtengo la actividad "Fútbol 5" de 10 participantes y precio 2500.0
