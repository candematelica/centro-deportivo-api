# language: es

Característica: Administración de canchas
  @wip
  Escenario: US2.1 - Creación exitosa de una cancha
    Dado que existe la actividad "Tenis"
    Cuando registro una cancha para actividad "Tenis"
    Entonces la cancha se registra exitosamente

  @wip
  Escenario: US2.2 - Creación fallida de una cancha sin actividad
    Dado que no existen actividades registradas
    Cuando registro una cancha para actividad "Tenis"
    Entonces la cancha no se registra
