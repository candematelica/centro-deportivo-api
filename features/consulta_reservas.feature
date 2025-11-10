# language: es
@wip
Característica: Consulta de reservas
  Antecedentes:
    Dado que soy un usuario registrado

  Escenario: US6.1 - Consulta de historial sin reservas
    Dado no he realizado reservas
    Cuando consulto mi historial de reservas
    Entonces no obtengo reservas

  Escenario: US6.2 - Consulta de historial con única reserva
    Dado he realizado la reserva para "Tenis" el día "03-11-2025" a las "15"
    Cuando consulto mi historial de reservas
    Entonces veo la reserva para "Tenis" el día "03-11-2025" a las "15"

  Escenario: US6.3 - Consulta de historial con múltiples reservas
    Dado he realizado la reserva para "Tenis" el día "03-11-2025" a las "15"
    Y he realizado la reserva para "Futbol 5" el día "10-11-2025" a las "15"
    Cuando consulto mi historial de reservas
    Entonces veo la reserva para "Tenis" el día "03-11-2025" a las "15"
    Y veo la reserva para "Futbol 5" el día "10-11-2025" a las "15"
