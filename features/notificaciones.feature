# language: es
Característica: Notificaciones
  Antecedentes:
    Dado hoy es "01-11-2025" y son las "12:00"
    Y que existe un usuario registrado "dani"
    Y que existe un usuario registrado "agus"
    Y que existe la actividad "Tenis" de 2 participantes con 1 cancha

  @wip
  Escenario: US14.1 Notificar reserva abierta completada
    Dado que el usuario "agus" creó una reserva abierta para "Tenis" el "03-11-2025" a las "15:00"
    Cuando el usuario "dani" se une a la reserva abierta para "Tenis" el "03-11-2025" a las "15:00"
    Entonces se notifica al usuario "agus" que se completó la reserva abierta para "Tenis" el "03-11-2025" a las "15:00"
    Y se notifica al usuario "dani" que se completó la reserva abierta para "Tenis" el "03-11-2025" a las "15:00"

  @wip
  Escenario: US14.2 Notificar reserva abierta cancelada por ocupación de su turno de reserva cerrada
    Dado que el usuario "agus" creó una reserva abierta para "Tenis" el "03-11-2025" a las "15:00"
    Cuando el usuario "dani" hace una reserva para "Tenis" el "03-11-2025" a las "15:00"
    Entonces se notifica al usuario "agus" que se canceló la reserva abierta para "Tenis" el "03-11-2025" a las "15:00"

  @wip
  Escenario: US14.3 Notificar reserva abierta cancelada por ocupación de su turno de reserva recurrente
    Dado que el usuario "agus" creó una reserva abierta para "Tenis" el "03-11-2025" a las "15:00"
    Cuando el usuario "dani" hace una reserva recurrente para "Tenis" los "lunes" a las "15:00"
    Entonces se notifica al usuario "agus" que se canceló la reserva abierta para "Tenis" el "03-11-2025" a las "15:00"
