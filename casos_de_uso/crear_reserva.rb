# rubocop:disable Metrics/ClassLength
class CrearReserva
  # TODO: Obtener desde alguna configuración dependiente de env, unificar con centro_deportivo
  HORA_APERTURA = 8
  HORA_CIERRE = 22
  DIAS_POR_WDAY = [
    DiaSemana::DOMINGO,
    DiaSemana::LUNES,
    DiaSemana::MARTES,
    DiaSemana::MIERCOLES,
    DiaSemana::JUEVES,
    DiaSemana::VIERNES,
    DiaSemana::SABADO
  ].freeze

  # rubocop:disable Metrics/ParameterLists
  def initialize(proveedor_fecha, repositorio_reservas, repositorio_usuarios, repositorio_actividades, repositorio_participantes_reserva, proveedor_clima, servicio_buscador_canchas_disponibles,
                 servicio_validador_disponibilidad_usuario)
    @proveedor_fecha = proveedor_fecha
    @repositorio_reservas = repositorio_reservas
    @repositorio_usuarios = repositorio_usuarios
    @repositorio_actividades = repositorio_actividades
    @repositorio_participantes_reserva = repositorio_participantes_reserva
    @proveedor_clima = proveedor_clima
    @servicio_buscador_canchas_disponibles = servicio_buscador_canchas_disponibles
    @servicio_validador_disponibilidad_usuario = servicio_validador_disponibilidad_usuario
  end
  # rubocop:enable Metrics/ParameterLists

  def ejecutar(usuario_id, actividad_id, fecha, horario, tipo)
    turno = validar_y_crear_turno(fecha, horario)
    usuario = obtener_y_validar_usuario(usuario_id)
    actividad = obtener_y_validar_actividad(actividad_id)

    @servicio_validador_disponibilidad_usuario.validar_disponibilidad(usuario_id, turno)
    verificar_condicion_climatica(turno)

    cancha = @servicio_buscador_canchas_disponibles.obtener_cancha_a_asignar(actividad, turno, tipo)
    crear_reserva(usuario, actividad, turno, tipo, cancha)
  end

  private

  def validar_y_crear_turno(fecha, horario)
    fecha_date = convertir_a_date(fecha)
    validar_fecha(fecha_date)
    validar_horario(fecha_date, horario)

    Turno.new(horario, fecha)
  end

  def convertir_a_date(fecha)
    fecha.respond_to?(:to_date) ? fecha.to_date : fecha
  end

  def validar_fecha(fecha_date)
    raise FechaNoValidaError if fecha_date < @proveedor_fecha.obtener_fecha_actual

    dia = dia_semana_desde_fecha(fecha_date)
    raise DiaNoHabilitadoError unless DiaSemana::HABILITADOS.include?(dia)
  end

  def dia_semana_desde_fecha(fecha_date)
    DIAS_POR_WDAY.fetch(fecha_date.wday)
  end

  def validar_horario(fecha_date, horario)
    validar_horario_no_pasado(fecha_date, horario)
    raise HorarioNoDisponibleError unless generar_horarios_habilitados.include?(horario)
  end

  def validar_horario_no_pasado(fecha_date, horario)
    return unless fecha_date == @proveedor_fecha.obtener_fecha_actual

    turno_time = crear_time_desde_horario(fecha_date, horario)
    hora_actual = normalizar_hora_actual

    raise HorarioNoValidoError if turno_time < hora_actual
  end

  def crear_time_desde_horario(fecha_date, horario)
    h, m = horario.split(':').map(&:to_i)
    Time.new(fecha_date.year, fecha_date.month, fecha_date.day, h, m)
  end

  def normalizar_hora_actual
    hora_actual = @proveedor_fecha.obtener_hora_actual
    hora_actual.respond_to?(:to_time) && !hora_actual.is_a?(Time) ? hora_actual.to_time : hora_actual
  end

  def obtener_y_validar_actividad(actividad_id)
    @repositorio_actividades.find(actividad_id)
  rescue ObjectNotFound => _e
    raise ActividadNoEncontradaError
  end

  def obtener_y_validar_usuario(usuario_id)
    usuario = @repositorio_usuarios.find(usuario_id)
    usuario.resetear_penalizacion_si_expiro(@proveedor_fecha.obtener_fecha_actual)
    raise UsuarioPenalizadoError if usuario.reputacion.penalizado?

    @repositorio_usuarios.save(usuario)
    usuario
  rescue ObjectNotFound => _e
    raise UsuarioNoEncontradoError
  end

  def crear_reserva(usuario, actividad, turno, tipo, cancha)
    reserva = ReservaFactory.crear(tipo, actividad, turno, usuario.id, cancha.id)
    @repositorio_reservas.save(reserva)

    actualizar_reservas_usuario(usuario)
    agregar_participante_a_reserva(reserva, usuario)

    reserva
  end

  def actualizar_reservas_usuario(usuario)
    usuario.reputacion.reservas_totales += 1
    @repositorio_usuarios.save(usuario)
  end

  # TODO: No resulta apropiado generar horarios como strings formateados, debería
  # refactorizarse una clase Horario o adentro de Turno/TurnoRecurrente - Este método
  # debería extraerse a un servicio puesto que se utiliza en varios lugares.
  def generar_horarios_habilitados
    horarios = []

    (HORA_APERTURA..HORA_CIERRE).each do |hora|
      horarios << format('%02d:00', hora)
    end

    horarios
  end

  def cancelar_reservas_incompletas_en_cancha(cancha, fecha, horario)
    @repositorio_reservas.find_by_fecha_horario_cancha_ids([cancha.id], fecha, horario).each do |reserva|
      next unless reserva.estado == Reserva::ESTADO_INCOMPLETA

      reserva.modificar_estado(Reserva::ESTADO_CANCELADA)
      @repositorio_reservas.save(reserva)
    end
  end

  def agregar_participante_a_reserva(reserva, participante)
    participante_reserva = ParticipanteReserva.new(nil, reserva:, participante:)
    @repositorio_participantes_reserva.save(participante_reserva)
  end

  def verificar_condicion_climatica(turno)
    raise CondicionClimaticaNoAptaParaReservaError if @proveedor_clima.obtener_pronostico(turno).puede_reservar? == false
  end
end

# rubocop:enable Metrics/ClassLength
