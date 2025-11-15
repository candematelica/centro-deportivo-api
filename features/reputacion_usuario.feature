# language: es
Característica: Reputación de usuario

Antecedentes:
  Dado que soy un usuario registrado

  @wip
  Escenario: US11.1 - Consulta de reputación con todas asistencias
    Dado que he asistido 5 veces
    Y he cancelado anticipadamente 0 veces
    Y he faltado 0 veces
    Cuando consulto mi reputación
    Entonces obtengo una reputación de 5.0 estrellas

  @wip
  Escenario: US11.2 - Consulta de reputación con cancelaciones anticipadas
    Dado que he asistido 5 veces
    Y he cancelado anticipadamente 3 veces
    Y he faltado 0 veces
    Cuando consulto mi reputación
    Entonces obtengo una reputación de 5.0 estrellas

  @wip
  Escenario: US11.3 - Consulta de reputación con inasistencias
    Dado que he asistido 6 veces
    Y he cancelado anticipadamente 0 veces
    Y he faltado 4 veces
    Cuando consulto mi reputación
    Entonces obtengo una reputación de 3.4 estrellas

  @wip
  Escenario: US11.4 - Consulta de reputación sin reservas
    Dado que nunca he reservado
    Cuando consulto mi reputación
    Entonces obtengo una reputación de 5.0 estrellas
