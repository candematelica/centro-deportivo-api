# language: es

Característica: Consulta de reservas
  Antecedentes:
    Dado que soy un usuario registrado
    Y que existe la actividad "Tenis" con 1 cancha
    Y que existe la actividad "Futbol 5" con 2 canchas
    Y hoy es "03-11-2025" y son las "12:00"
    Y que el centro deportivo está configurado en el horario de "08" a "22" horas

  @acceptance
  Escenario: US6.1 - Consulta de historial sin reservas
    Dado no he realizado reservas
    Cuando consulto mi historial de reservas
    Entonces no obtengo reservas

  Escenario: US6.2 - Consulta de historial con única reserva
    Dado he realizado la reserva para "Tenis" el día "03-11-2025" a las "15:00"
    Cuando consulto mi historial de reservas
    Entonces veo la reserva para "Tenis" el día "03-11-2025" a las "15:00"

  Escenario: US6.3 - Consulta de historial con múltiples reservas
    Dado he realizado la reserva para "Tenis" el día "08-11-2025" a las "16:00"
    Y he realizado la reserva para "Futbol 5" el día "10-11-2025" a las "15:00"
    Cuando consulto mi historial de reservas
    Entonces veo la reserva para "Tenis" el día "08-11-2025" a las "16:00"
    Y veo la reserva para "Futbol 5" el día "10-11-2025" a las "15:00"
