# language: es
Característica: Solapamiento de reservas
Antecedentes:
    Dado que soy un usuario registrado
    Y que existe otro usuario registrado "agus"
    Y que existe la actividad "Tenis" de 2 participantes
    Y que existe la actividad "Ajedrez" de 2 participantes
    Y hoy es "03-11-2025" y son las "12"

Escenario: US23.1 - No puedo unirme a una reserva abierta que ya participo
    Dado que el usuario "agus" creó una reserva abierta para "Tenis" el "03-11-2025" a las "15:00"
    Y me uní a la reserva abierta para "Tenis" el "10-11-2025" a las "15:00"
    Cuando me quiero unir nuevamente a la reserva abierta para "Tenis" el "10-11-2025" a las "15:00"
    Entonces no puedo unirme a la reserva debido a que ya cuento con una reserva en ese horario

Escenario: US23.2 - Reserva recurrente fallida por solapamiento con otra reserva
    Dado que hice una reserva recurrente para la actividad "Tenis" los "lunes" a las "15:00"
    Cuando  quiero hacer una reserva recurrente para la actividad "Ajedrez" los "lunes" a las "15:00"
    Entonces no se realiza la reserva debido a que ya cuento con una reserva en ese horario

  Escenario: US23.3 - Reserva fallida por falta solapamiento con otra reserva
    Dado que hice una reserva para "Ajedrez" los "10-11-2025" a las "15:00"
    Cuando quiero hacer una reserva para "Tenis" los "10-11-2025" a las "15:00"
    Entonces no se realiza la reserva debido a que ya cuento con una reserva en ese horario
