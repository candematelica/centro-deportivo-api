class ServicioBuscadorCanchasDisponibles
  def initialize(repositorio_canchas, repositorio_reservas, repositorio_reservas_recurrentes, repositorio_participantes, servicio_enviador_notificaciones)
    @repositorio_canchas = repositorio_canchas
    @repositorio_reservas = repositorio_reservas
    @repositorio_reservas_recurrentes = repositorio_reservas_recurrentes
    @repositorio_participantes = repositorio_participantes
    @servicio_enviador_notificaciones = servicio_enviador_notificaciones
  end

  # Obtiene una cancha disponible para el horario indicado,
  # asignando una cancha vacía si hay, o una incompleta si no.
  #
  # En caso de asignar una incompleta a una reserva cerrada, se cancelan las reservas
  # incompletas en dicha cancha para el horario indicado.
  def obtener_cancha_a_asignar(actividad, turno, tipo)
    resultados = obtener_resultados_de_busqueda(actividad, turno.fecha)

    cancha = resultados.buscar_vacias(turno.horario).first
    debe_cancelar_incompletas = false

    # En caso de que no se consiguiera una vacía, busca una incompleta
    if cancha.nil?
      cancha = resultados.buscar_incompletas(turno.horario).first
      debe_cancelar_incompletas = (tipo == ReservaCerrada::TIPO)
    end

    raise HorarioNoDisponibleError if cancha.nil?

    cancelar_reservas_incompletas_en_cancha(resultados, turno.horario, cancha) if debe_cancelar_incompletas

    cancha
  end

  # Obtiene una cancha recurrente disponible para el horario indicado,
  # asignando una cancha vacía si hay, o una incompleta si no.
  #
  # En caso de asignar una incompleta a una reserva cerrada, se cancelan las reservas
  # incompletas en dicha cancha para el horario indicado.
  def obtener_cancha_recurrente_a_asignar(actividad, turno_recurrente)
    resultados = obtener_resultados_de_busqueda_recurrente(actividad, turno_recurrente.dia_semana)

    cancha = resultados.buscar_vacias(turno_recurrente.horario).first
    debe_cancelar_incompletas = false

    # En caso de que no se consiguiera una vacía, busca una incompleta
    if cancha.nil?
      cancha = resultados.buscar_incompletas(turno_recurrente.horario).first
      debe_cancelar_incompletas = true
    end

    raise HorarioNoDisponibleError if cancha.nil?

    cancelar_reservas_incompletas_en_cancha(resultados, turno_recurrente.horario, cancha) if debe_cancelar_incompletas

    cancha
  end

  # Obtiene todas las canchas disponibles (vacías o incompletas)
  # para el horario indicado.
  def obtener_canchas_disponibles(actividad, turno)
    resultados = obtener_resultados_de_busqueda(actividad, turno.fecha)

    vacias = resultados.buscar_vacias(turno.horario)
    incompletas = resultados.buscar_incompletas(turno.horario)
    vacias + incompletas
  end

  # Obtiene todas las canchas disponibles recurrentemente (vacías o incompletas)
  # para el horario indicado.
  def obtener_canchas_recurrentes_disponibles(actividad, turno_recurrente)
    resultados = obtener_resultados_de_busqueda_recurrente(actividad, turno_recurrente.dia_semana)

    vacias = resultados.buscar_vacias(turno_recurrente.horario)
    incompletas = resultados.buscar_incompletas(turno_recurrente.horario)
    vacias + incompletas
  end

  private

  def obtener_resultados_de_busqueda(actividad, fecha)
    canchas = @repositorio_canchas.find_by_actividad(actividad.id)
    reservas = @repositorio_reservas.find_by_fecha_cancha_ids(canchas.map(&:id), fecha).filter do |reserva|
      reserva.estado == Reserva::ESTADO_CONFIRMADA || reserva.estado == Reserva::ESTADO_INCOMPLETA
    end
    reservas_recurrentes = @repositorio_reservas_recurrentes.find_by_dia_semana_y_canchas(obtener_dia_semana(fecha), canchas).filter do |reserva|
      reserva.estado == ReservaRecurrente::ESTADO_ACTIVA
    end

    ResultadosBusquedaDeCanchas.new(canchas, reservas, reservas_recurrentes)
  end

  def obtener_resultados_de_busqueda_recurrente(actividad, dia_semana)
    canchas = @repositorio_canchas.find_by_actividad(actividad.id)
    reservas = @repositorio_reservas.find_by_dia_y_canchas(dia_semana, canchas).filter do |reserva|
      reserva.estado == Reserva::ESTADO_CONFIRMADA || reserva.estado == Reserva::ESTADO_INCOMPLETA
    end
    reservas_recurrentes = @repositorio_reservas_recurrentes.find_by_dia_semana_y_canchas(dia_semana, canchas).filter do |reserva|
      reserva.estado == ReservaRecurrente::ESTADO_ACTIVA
    end

    ResultadosBusquedaDeCanchas.new(canchas, reservas, reservas_recurrentes)
  end

  def cancelar_reservas_incompletas_en_cancha(resultados, horario, cancha)
    resultados.reservas_incompletas_en_cancha(horario, cancha.id).each do |reserva|
      next unless reserva.estado == Reserva::ESTADO_INCOMPLETA

      reserva.modificar_estado(Reserva::ESTADO_CANCELADA)
      @repositorio_reservas.save(reserva)

      participantes = @repositorio_participantes.find_by_reserva(reserva.id)
      participantes.each do |participante|
        notificacion = NotificacionReservaAbiertaCancelada.new(
          participante.participante,
          reserva
        )
        @servicio_enviador_notificaciones.enviar(notificacion)
      end
    end
  end

  def obtener_dia_semana(fecha)
    dias = [DiaSemana::DOMINGO, DiaSemana::LUNES, DiaSemana::MARTES, DiaSemana::MIERCOLES, DiaSemana::JUEVES, DiaSemana::VIERNES, DiaSemana::SABADO]
    dias[fecha.wday]
  end
end

# Clase utilitaria para manejo de estado en la búsqueda de resultados,
# permitiendo reutilizar lógica común entre distintos métodos de búsqueda y asignación,
# sin agregar estado al servicio.
class ResultadosBusquedaDeCanchas
  def initialize(canchas, reservas, reservas_recurrentes)
    @canchas = canchas
    @reservas = reservas
    @reservas_recurrentes = reservas_recurrentes
  end

  def buscar_vacias(horario)
    @canchas.filter do |cancha|
      next false if hay_reserva_confirmada_en_horario?(horario, cancha.id)
      next false if hay_reserva_incompleta_en_horario?(horario, cancha.id)
      next false if hay_reserva_recurrente_en_horario?(horario, cancha.id)

      true
    end
  end

  def buscar_incompletas(horario)
    @canchas.filter do |cancha|
      hay_reserva_incompleta_en_horario?(horario, cancha.id)
    end
  end

  def reservas_incompletas_en_cancha(horario, cancha_id)
    @reservas.select do |reserva|
      reserva.cancha_id == cancha_id && reserva.turno.horario == horario && reserva.estado == Reserva::ESTADO_INCOMPLETA
    end
  end

  def hay_reserva_confirmada_en_horario?(horario, cancha_id)
    @reservas.any? { |reserva| reserva.cancha_id == cancha_id && reserva.turno.horario == horario && reserva.estado == Reserva::ESTADO_CONFIRMADA }
  end

  def hay_reserva_recurrente_en_horario?(horario, cancha_id)
    @reservas_recurrentes.any? do |reserva_recurrente|
      reserva_recurrente.estado == ReservaRecurrente::ESTADO_ACTIVA && reserva_recurrente.cancha_id == cancha_id && reserva_recurrente.horario == horario
    end
  end

  def hay_reserva_incompleta_en_horario?(horario, cancha_id)
    @reservas.any? { |reserva| reserva.cancha_id == cancha_id && reserva.turno.horario == horario && reserva.estado == Reserva::ESTADO_INCOMPLETA }
  end
end
