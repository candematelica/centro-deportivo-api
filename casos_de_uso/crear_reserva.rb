class CrearReserva
  # TODO: Obtener desde alguna configuración dependiente de env, unificar con centro_deportivo
  HORA_APERTURA = 8
  HORA_CIERRE = 22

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
    raise HorarioNoDisponibleError unless generar_horarios_habilitados.include?(horario)

    usuario = obtener_y_validar_usuario(usuario_id)
    # usuario.resetear_penalizacion_si_expiro(@proveedor_fecha.obtener_fecha_actual)
    actividad = obtener_y_validar_actividad(actividad_id)
    turno = Turno.new(horario, fecha)
    verificar_reserva_solapada(usuario_id, turno)
    verificar_condicion_climatica(turno)
    cancha = @servicio_buscador_canchas_disponibles.obtener_cancha_a_asignar(actividad, turno, tipo)
    crear_reserva(usuario, actividad, turno, tipo, cancha)
  end

  private

  def verificar_reserva_solapada(usuario_id, turno)
    reservas_usuario = @repositorio_reservas.find_by_usuario(usuario_id) || []
    reservas_usuario.each do |reserva|
      raise ReservaSolapadaError if reserva.se_solapa_con?(usuario_id, turno)
    end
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
    # TODO: Delegar responsabilidad a ReservaAbierta, que internamente almacene sus participantes.
    agregar_participante_a_reserva(reserva, usuario)

    reserva
  end

  def actualizar_reservas_usuario(usuario)
    usuario.reputacion.reservas_totales += 1
    @repositorio_usuarios.save(usuario)
  end

  # TODO: Extraer a configuración modelada, quizás un método Configuracion.obtener_horarios_habilitados
  def generar_horarios_habilitados
    horarios = []

    (HORA_APERTURA..HORA_CIERRE).each do |hora|
      horarios << format('%02d:00', hora)
    end

    horarios
  end

  # TODO: Extraer a servicio para reutilizar con reservas recurrentes también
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
