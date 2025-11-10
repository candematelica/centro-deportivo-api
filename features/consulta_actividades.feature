# language: es

Característica: Consulta de actividades
  Antecedentes:
    Dado que soy un usuario registrado

  Escenario: US4.1 - Consulta de actividades con única opción
    Dado que se ofrece la actividad "Tenis" de 2 participantes y precio 1000.0
    Cuando consulto las actividades ofrecidas
    Entonces se muestra la actividad "Tenis" de 2 participantes y precio 1000.0

  Escenario: US4.2 - Consulta de actividades con varias opciones
    Dado que se ofrece la actividad "Tenis" de 2 participantes y precio 1000.0
    Y que se ofrece la actividad "Futbol 5" de 10 participantes y precio 2500.0
    Cuando consulto las actividades ofrecidas
    Entonces se muestra la actividad "Tenis" de 2 participantes y precio 1000.0
    Y  se muestra la actividad "Futbol 5" de 10 participantes y precio 2500.0
