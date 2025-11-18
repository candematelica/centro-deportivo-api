# language: es
Característica: Reserva de cancha recurrente

  Antecedentes:
    Dado que existe un usuario registrado "agus"
    Y que existe un usuario registrado "dani"
    Y que existe un usuario registrado "cande"
    Y hoy es "03-11-2025" y son las "12:00"

  Escenario: US15.1 - Reserva recurrente de cancha exitosa
    Dado que soy un usuario registrado
    Y que existe la actividad "Tenis" con 1 cancha
    Cuando hago una reserva recurrente para la actividad "Tenis" los "lunes" a las "15:00"
    Y consulto mi historial de reservas recurrentes
    Entonces veo la reserva recurrente para "Tenis" los "lunes" a las "15:00" con próxima fecha "10-11-2025"

  Escenario: US15.2 - Múltiples reservas recurrentes exitosas
    Dado que existe la actividad "Tenis" con 2 canchas
    Cuando el usuario "agus" hace una reserva recurrente para "Tenis" los "martes" a las "15:00"
    Y el usuario "dani" hace una reserva recurrente para "Tenis" los "martes" a las "15:00"
    Entonces se realiza la reserva recurrente exitosamente

  @wip
  Escenario: US15.3 - Reserva recurente fallida por falta de disponibilidad
    Dado que existe la actividad "Tenis" con 1 cancha
    Y que el usuario "agus" hizo una reserva para "Tenis" el "04-11-2025" a las "15:00"
    Cuando el usuario "dani" hace una reserva recurrente para "Tenis" los "martes" a las "15:00"
    Entonces no se realiza la reserva

  @wip
  Escenario: US15.4 - Reserva fallida por falta de disponibilidad
    Dado que existe la actividad "Tenis" con 1 cancha
    Y el usuario "dani" hace una reserva recurrente para "Tenis" los "martes" a las "15:00"
    Cuando el usuario "agus" hace una reserva para "Tenis" los "11-11-2025" a las "15:00"
    Entonces no se realiza la reserva
