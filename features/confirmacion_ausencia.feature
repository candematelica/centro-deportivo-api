# language: es
Característica: Confirmación de ausencia
  Como Administrador
  Quiero confirmar la ausencia de una reserva
  Para mantener un registro confiable de participación y aplicar sanciones cuando corresponda

  Antecedentes:
    Dado que existe la actividad "Tenis" con 1 cancha
    Y hoy es "01-11-2025" y son las "12:00"

  Escenario: US9.1 - Confirmación de ausencia
    Dado que existe una reserva para la actividad "Tenis" el "01-11-2025" a las "10:00"
    Cuando confirmo la ausencia de esa reserva
    Entonces el estado de la reserva es "ausente"

  Escenario: US9.2 - Confirmación fallida de turno futuro
    Dado que existe una reserva para la actividad "Tenis" el "02-11-2025" a las "10:00"
    Cuando confirmo la ausencia de esa reserva
    Entonces no es posible confirmar la ausencia

  Escenario: US9.3 - Visualización de reserva ausente como usuario
    Dado que soy un usuario registrado
    Y que realicé una reserva para la actividad "Tenis" el "30-10-2025" a las "10:00" y no asistí
    Cuando consulto mi historial de reservas
    Entonces veo la reserva para "Tenis" el día "30-10-2025" a las "10:00" con estado "ausente"

  @wip
  Escenario: US9.4 - Visualización de reserva asistida como usuario
    Dado que soy un usuario registrado
    Y que realicé una reserva para la actividad "Tenis" el "30-10-2025" a las "10:00" y asistí
    Cuando consulto mi historial de reservas
    Entonces veo la reserva para "Tenis" el día "30-10-2025" a las "10:00" con estado "asistida"
