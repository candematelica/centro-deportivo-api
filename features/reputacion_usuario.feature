# language: es
Característica: Reputación de usuario

Antecedentes:
  Dado que soy un usuario registrado

  Escenario: US11.1 - Consulta de reputación con todas asistencias
    Dado que he asistido 5 veces
    Y he cancelado anticipadamente 0 veces
    Y he faltado 0 veces
    Cuando consulto mi reputación
    Entonces obtengo una reputación de 5.0 estrellas

  Escenario: US11.2 - Consulta de reputación con cancelaciones anticipadas
    Dado que he asistido 5 veces
    Y he cancelado anticipadamente 3 veces
    Y he faltado 0 veces
    Cuando consulto mi reputación
    Entonces obtengo una reputación de 5.0 estrellas

  Escenario: US11.3 - Consulta de reputación con inasistencias
    Dado que he asistido 6 veces
    Y he cancelado anticipadamente 0 veces
    Y he faltado 4 veces
    Cuando consulto mi reputación
    Entonces obtengo una reputación de 3.4 estrellas

  Escenario: US11.4 - Consulta de reputación sin reservas
    Dado que nunca he reservado
    Cuando consulto mi reputación
    Entonces obtengo una reputación de 5.0 estrellas

  Escenario: US10.1 - Bloqueo de reserva a usuario con baja reputación
    Dado un usuario con una reputación de 2.5 estrellas
    Cuando intenta reservar un turno
    Entonces obtiene un mensaje de error que me lo prohibe
@wip
  Escenario: US21.1 Reiniciar reputación
    Dado que he sido penalizado el día "22-10-2025" teniendo 0 asistencias, 1 inasistencia y 0 cancelacion
    Cuando transcurre un mes
    Entonces mi reputación se reinicia
    Y puedo realizar una reserva para "Tenis" para el día "23-11-2025" a las "15:00"

