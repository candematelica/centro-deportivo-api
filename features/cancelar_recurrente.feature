#language: es
Característica: Cancelación de reservas recurrentes
  Como Cliente
  Quiero poder cancelar una reserva recurrente permanentemente
  Para evitar penalizaciones

  Antecedentes:
    Dado que soy un usuario registrado
    Y que existe la actividad "Tenis" con 1 cancha
    Y hoy es "03-11-2025" y son las "10:00"
@wip
  Escenario: US12.1 - Cancelación de reserva recurrente exitosa
    Dado que el día "01-11-2025" realicé una reserva recurrente para "Tenis" los días "Viernes" a las "15:00"
    Cuando cancelo mi reserva recurrente para "Tenis" los días "Viernes" a las "15:00"
    Entonces se cancela exitosamente
@wip
  Escenario: US12.2 - Reservar luego de cancelación de reserva recurrente exitosa
    Dado que el día "01-11-2025" realicé una reserva recurrente para "Tenis" los días "Viernes" a las "15:00"
    Cuando cancelo mi reserva recurrente para "Tenis" los días "Viernes" a las "15:00"
    Y realizo una reserva única para "Tenis" para el día "08-11-2025" a las "15:00"
    Entonces se reserva exitosamente
