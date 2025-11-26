# language: es

Característica: Reserva de cancha con pronóstico climático
Antecedentes:
    Dado hoy es "01-11-2025" y son las "12:00"
    Y que soy un usuario registrado
    Y que existe la actividad "Tenis" con 1 cancha
    
  @acceptance
  Escenario: US8.1 No es posible reservar si se pronostica lluvia
    Dado que se pronostica lluvia para el "03-11-2025" a las "12:00"
    Cuando hago una reserva para "Tenis" el "03-11-2025" a las "12:00"
    Entonces no se realiza la reserva por mal clima

  @acceptance
  Escenario: US8.2 Reserva exitosa sin pronóstico de lluvia
    Dado que no se pronostica lluvia para el "03-11-2025" a las "12:00"
    Cuando hago una reserva para "Tenis" el "03-11-2025" a las "12:00"
    Entonces se realiza la reserva

  @acceptance
  Escenario: US8.3 - Reserva recurrente de cancha exitosa
      Dado que se pronostica lluvia para el "03-11-2025" a las "12:00"
      Cuando hago una reserva recurrente para la actividad "Tenis" los "lunes" a las "12:00"
      Entonces se realiza la reserva recurrente exitosamente

  @acceptance
  Escenario: US8.4 - No es posible realizar una reserva abierta si se pronostica lluvia
      Dado que se pronostica lluvia para el "03-11-2025" a las "12:00"
      Cuando creo una reserva abierta para "Tenis" el "03-11-2025" a las "12:00"
      Entonces no se realiza la reserva por mal clima
