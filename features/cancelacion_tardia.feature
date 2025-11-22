# language: es

Característica:  Cancelación de turno con poca antelación

  Antecedentes:
    Dado que existe la actividad "Tenis" con 1 cancha
    Y hoy es "06-11-2025" y son las "12:00"

    @wip
  Escenario: US31.1 Cancelar un turno cerrado 24 horas antes se toma como inasistencia
    Dado el usuario "dani" con reputacion 5.0 a causa de 5 asistencias y 0 inasistencias
    Y ha realizado una reserva cerrada para "Tenis" para el día "07-11-2025" a las "15:00"
    Cuando el usuario cancela su reserva el día "07-11-2025" a las "14:00"
    Entonces su reputación baja a "4.0" debido a que no canceló con anticipación

  @wip
  Escenario: US31.2 Cancelar un turno cerrado 24 horas antes libera la reserva
    Dado que el usuario "dani" ha realizado una reserva cerrada para "Tenis" para el día "22-11-2025" a las "15:00"
    Cuando el día "22-11-2025"  a las "10:00" cancela su turno exitosamente
    Entonces el turno para "Tenis" del "22-11-2025" a las "15:00" vuelve a estar disponible para nuevas reservas

  @wip
  Escenario: US31.3 Cancelar un turno recurrente 24 horas antes se toma como inasistencia
    Dado el usuario "dani" con reputacion 5.0 a causa de 5 asistencias y 0 inasistencias
    Y ha realizado una reserva recurrente para "Tenis" para los días "viernes" a las "15:00"
    Y su próxima fecha es "07-11-2025"
    Cuando el usuario cancela su reserva recurrente el día "06-11-2025" a las "19:00"
    Entonces su reputación baja a "4.0" debido a que no canceló con anticipación
