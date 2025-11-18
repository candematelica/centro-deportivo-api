#language: es
Característica: Reserva abierta de cancha
  Antecedentes:
    Dado que existe la actividad "Tenis" de 2 participantes
    Y que existe la actividad "Tenis Parejas" de 4 participantes
    Y que soy un usuario registrado
    Y que existe otro usuario registrado "agus"
    Y que existe otro usuario registrado "dani"
    Y hoy es "03-11-2025" y son las "12"


  Escenario: US13.1 - Creación exitosa de reserva abierta
    Dado que no existen turnos reservados
    Cuando creo una reserva abierta para "Tenis" el "09-11-2025" a las "15:00"
    Entonces se crea la reserva abierta exitosamente
    Y puedo ver la reserva abierta para "Tenis" el "09-11-2025" a las "15:00" en mis reservas

  Escenario: US13.2 - Búsqueda de reservas abiertas
    Dado que el usuario "agus" creó una reserva abierta para "Tenis" el "03-11-2025" a las "15:00"
    Cuando busco las reservas abiertas para "Tenis"
    Entonces veo una reserva abierta para "Tenis" el "03-11-2025" a las "15:00" con 1 participante faltante


  Escenario: US13.3 - Unión a reserva abierta incompleta
    Dado que el usuario "agus" creó una reserva abierta para "Tenis Parejas" el "03-11-2025" a las "15:00"
    Cuando me uno a la reserva abierta para "Tenis Parejas" el "03-11-2025" a las "15:00"
    Y busco las reservas abiertas para "Tenis Parejas"
    Entonces veo una reserva abierta para "Tenis Parejas" el "03-11-2025" a las "15:00" con 2 participantes faltante
    Y puedo ver la reserva abierta para "Tenis Parejas" el "03-11-2025" a las "15:00" en mis reservas con estado "incompleta"

# revisar comparacion entre 13.3 y 13.6, uno chequea mis reservas y el otro no
    Escenario: US13.6 - Unión a reserva abierta incompleta
    Dado que el usuario "agus" creó una reserva abierta para "Tenis Parejas" el "03-11-2025" a las "15:00"
    Cuando me uno a la reserva abierta para "Tenis Parejas" el "03-11-2025" a las "15:00"
    Y veo mis reservas
    Entonces veo una reserva abierta para "Tenis Parejas" el "03-11-2025" a las "15:00" con con estado "incompleta"
      
  Escenario: US13.4 - Completar reserva abierta
    Dado que el usuario "agus" creó una reserva abierta para "Tenis" el "03-11-2025" a las "15:00"
    Cuando me uno a la reserva abierta para "Tenis" el "03-11-2025" a las "15:00"
    Y busco las reservas abiertas para "Tenis"
    Entonces no veo reservas abiertas
    Y puedo ver la reserva abierta para "Tenis" el "03-11-2025" a las "15:00" en mis reservas con estado "confirmada"
    
  Escenario: US13.5 - Una reserva cerrada puede ocupar el turno de una reserva abierta incompleta
    Dado que el usuario "agus" creó una reserva abierta para "Tenis" el "03-11-2025" a las "15:00"
    Cuando el usuario "dani" hace una reserva para "Tenis" el "03-11-2025" a las "15:00"
    Entonces la reserva abierta para "Tenis" el "03-11-2025" a las "15:00" tiene estado "cancelada"

