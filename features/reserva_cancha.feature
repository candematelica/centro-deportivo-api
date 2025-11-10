# language: es

Característica: Reserva de cancha
  Antecedentes:
    Dado que existe un usuario registrado "agus"
    Y que existe un usuario registrado "dani"
    Y que existe un usuario registrado "cande"
    Y hoy es "03-11-2025" y son las "12:00"

  Escenario: US5.1 - Reserva de cancha exitosa
    Dado que existe la actividad "Tenis" con 2 canchas
    Cuando el usuario "agus" hace una reserva para "03-11-2025" a las "15:00" de la actividad "Tenis"
    Entonces se reserva exitosamente

  Escenario: US5.2 - Múltiples reservas 
    Dado que existe la actividad "Tenis" con 2 canchas
    Cuando el usuario "agus" hace una reserva para "03-11-2025" a las "15:00" de la actividad "Tenis"
    Y el usuario "dani" hace una reserva para "03-11-2025" a las "15:00" de la actividad "Tenis"
    Entonces se reserva exitosamente

  Escenario: US5.3 - Reserva fallida por falta de disponibilidad 
    Dado que existe la actividad "Tenis" con 2 canchas
    Cuando el usuario "agus" hace una reserva para "03-11-2025" a las "15:00" de la actividad "Tenis"
    Y el usuario "dani" hace una reserva para "03-11-2025" a las "15:00" de la actividad "Tenis"
    Y el usuario "cande" hace una reserva para "03-11-2025" a las "15:00" de la actividad "Tenis"
    Entonces no se realiza la reserva

  Escenario: US5.4 - Reserva exitosa en diferentes turnos 
    Dado que existe la actividad "Tenis" con 1 cancha
    Cuando el usuario "agus" hace una reserva para "03-11-2025" a las "15:00" de la actividad "Tenis"
    Y el usuario "dani" hace una reserva para "03-11-2025" a las "16:00" de la actividad "Tenis"
    Entonces se reserva exitosamente

  Escenario: US5.5 - Reserva exitosa en diferentes actividades 
    Dado que existe la actividad "Tenis" con 1 cancha
    Y que existe la actividad "Futbol 5" con 1 cancha
    Cuando el usuario "agus" hace una reserva para "03-11-2025" a las "15:00" de la actividad "Tenis"
    Y el usuario "dani" hace una reserva para "03-11-2025" a las "15:00" de la actividad "Futbol 5"
    Entonces se reserva exitosamente
