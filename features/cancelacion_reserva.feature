# language: es
Característica: Cancelación de reservas
  Antecedentes:
    Dado que soy un usuario registrado
    Y que existe la actividad "Tenis" con 1 cancha
    Y hoy es "01-11-2025" y son las "12:00"

  @wip
  Escenario: US7.1 - Cancelación de reserva exitosa con anticipación válida
    Dado he realizado la reserva para "Tenis" el día "03-11-2025" a las "15:00"
    Cuando cancelo mi reserva de "Tenis" el día "03-11-2025" a las "15:00"
    Entonces se cancela exitosamente

  @wip
  Escenario: US7.2 - Reserva exitosa de turno previamente cancelado con anticipación válida
    Dado he realizado la reserva para "Tenis" el día "03-11-2025" a las "15:00" y la he cancelado
    Cuando realizo la reserva para "Tenis" el día "03-11-2025" a las "15:00"
    Entonces se reserva exitosamente 
