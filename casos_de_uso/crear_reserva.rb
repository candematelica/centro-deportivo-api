class CrearReserva
  # TODO: Obtener desde alguna configuración dependiente de env, unificar con centro_deportivo
  HORA_APERTURA = 8
  HORA_CIERRE = 22

  # TODO: Analizar simplificar repo actividades+cancha+recurrentes en servicio de búsqueda de canchas disponibles.
  # rubocop:disable Metrics/ParameterLists
  def initialize(proveedor_fecha, repositorio_reservas_recurrentes,
                 repositorio_reservas, repositorio_usuarios, repositorio_actividades, repositorio_canchas, repositorio_participante_reserva, proveedor_clima)
    @proveedor_fecha = proveedor_fecha
    @repositorio_reservas = repositorio_reservas
    @repositorio_reservas_recurrentes = repositorio_reservas_recurrentes
    @repositorio_usuarios = repositorio_usuarios
    @repositorio_actividades = repositorio_actividades
    @repositorio_canchas = repositorio_canchas
    @repositorio_participante_reserva = repositorio_participante_reserva
    @proveedor_clima = proveedor_clima
  end
  # rubocop:enable Metrics/ParameterLists

  def ejecutar(usuario_id, actividad_id, fecha, horario, tipo)
    raise HorarioNoDisponibleError unless generar_horarios_habilitados.include?(horario)

    usuario = obtener_y_validar_usuario(usuario_id)
    # usuario.resetear_penalizacion_si_expiro(@proveedor_fecha.obtener_fecha_actual)
    actividad = obtener_y_validar_actividad(actividad_id)
    turno = Turno.new(horario, fecha)
    verificar_condicion_climatica(turno)
    cancha = obtener_cancha_asignada(actividad, fecha, horario, tipo)

    crear_reserva(usuario, actividad, turno, tipo, cancha)
  end

  private

  def obtener_y_validar_actividad(actividad_id)
    @repositorio_actividades.find(actividad_id)
  rescue ObjectNotFound => _e
    raise ActividadNoEncontradaError
  end

  def obtener_y_validar_usuario(usuario_id)
    usuario = @repositorio_usuarios.find(usuario_id)
    usuario.resetear_penalizacion_si_expiro(@proveedor_fecha.obtener_fecha_actual)
    raise UsuarioPenalizadoError if usuario.penalizado?

    @repositorio_usuarios.save(usuario)
    usuario
  rescue ObjectNotFound => _e
    raise UsuarioNoEncontradoError
  end

  def crear_reserva(usuario, actividad, turno, tipo, cancha)
    reserva = ReservaFactory.crear(tipo, actividad.id, turno, usuario.id, cancha.id)
    @repositorio_reservas.save(reserva)

    actualizar_reservas_usuario(usuario)
    # TODO: Delegar responsabilidad a ReservaAbierta, que internamente almacene sus participantes.
    agregar_participante_a_reserva(reserva, usuario)

    reserva
  end

  def actualizar_reservas_usuario(usuario)
    usuario.reputacion_reservas_totales += 1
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

  def obtener_cancha_asignada(actividad, fecha, horario, tipo)
    buscador_canchas = BuscadorCanchasDisponibles.new(
      @repositorio_canchas,
      @repositorio_reservas,
      @repositorio_reservas_recurrentes,
      fecha,
      actividad
    )

    # TODO: Delegar esta responsabilidad al buscador de canchas, de
    # tal forma que devuelva la cancha a utilizar directamente, y buscar reutilizarla en recurrente
    # también.
    cancha = nil
    canchas_vacias = buscador_canchas.buscar_vacias(horario)
    if canchas_vacias.any?
      cancha = canchas_vacias.first
    else
      canchas_incompletas = buscador_canchas.buscar_incompletas(horario)
      if canchas_incompletas.any?
        cancha = canchas_incompletas.first
      else
        raise HorarioNoDisponibleError
      end
    end

    cancelar_reservas_incompletas_en_cancha(cancha, fecha, horario) if tipo == Reserva::RESERVA_CERRADA

    cancha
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
    @repositorio_participante_reserva.save(participante_reserva)
  end

  def verificar_condicion_climatica(turno)
    raise CondicionClimaticaNoAptaParaReservaError if @proveedor_clima.obtener_pronostico(turno).puede_reservar? == false
  end
end
