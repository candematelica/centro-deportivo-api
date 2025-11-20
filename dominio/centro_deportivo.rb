require_relative '../errors/base'
require_relative '../errors/reservas_errors'

class ActividadNoEncontradaError < CentroDeportivoError; end
class FechaReservaFuturaError < CentroDeportivoError; end
class UsuarioNoEncontradoError < CentroDeportivoError; end
class NoEsPosibleConfirmarAusencia < CentroDeportivoError; end
class UsuarioPenalizadoError < CentroDeportivoError; end
class ReservaYaConfirmadaError < CentroDeportivoError; end
class ReservaNoEncontradaError < CentroDeportivoError; end

class TipoDeReservaInvalidoError < CentroDeportivoError; end

# rubocop:disable Metrics/ClassLength
class CentroDeportivo
  HORA_APERTURA = 8
  HORA_CIERRE = 22
  RANGO_DIAS_RESERVA = 7
  REPUTACION_PENALIZACION = 3.8
  DIAS_PENALIZACION_AUSENCIA = 30

  # rubocop:disable Metrics/ParameterLists
  def initialize(repositorio_usuarios, repositorio_actividades, repositorio_canchas, proveedor_fecha, repositorio_reservas, repositorio_participante_reserva, repositorio_reservas_recurrentes)
    @repositorio_usuarios = repositorio_usuarios
    @repositorio_actividades = repositorio_actividades
    @repositorio_canchas = repositorio_canchas
    @proveedor_fecha = proveedor_fecha
    @repositorio_reservas = repositorio_reservas
    @repositorio_participante_reserva = repositorio_participante_reserva
    @repositorio_reservas_recurrentes = repositorio_reservas_recurrentes
  end

  # rubocop:able Metrics/ParameterLists
  def crear_usuario(email, nombre, username)
    usuario = Usuario.new(email, nombre, username)
    @repositorio_usuarios.save(usuario)
    usuario
  end

  def usuarios
    @repositorio_usuarios.all
  end

  def crear_actividad(nombre, participantes, precio)
    actividad = Actividad.new(nombre, participantes, precio)
    @repositorio_actividades.save(actividad)
    actividad
  end

  def buscar_actividades
    @repositorio_actividades.all
  end

  def crear_cancha(id_actividad)
    validar_actividad_existente(id_actividad)

    cancha = Cancha.new(id_actividad)
    @repositorio_canchas.save(cancha)
    cancha
  end

  def buscar_canchas
    @repositorio_canchas.all
  end

  def buscar_canchas_por_actividad(id_actividad)
    validar_actividad_existente(id_actividad)

    @repositorio_canchas.find_by_actividad(id_actividad)
  end

  def buscar_fechas_disponibles(id_actividad)
    validar_actividad_existente(id_actividad)

    fecha_actual = @proveedor_fecha.obtener_fecha_actual
    (0...RANGO_DIAS_RESERVA).map { |i| fecha_actual + i }
  end

  def obtener_participantes_de_reserva(reserva_id)
    participantes_reserva = @repositorio_participante_reserva.find_by_reserva(reserva_id)
    participantes_reserva.map do |pr|
      @repositorio_usuarios.find(pr.participante.id)
    end
  end

  def buscar_horarios_disponibles(id_actividad, fecha)
    validar_actividad_existente(id_actividad)
    fecha_parseada = parsear_fecha(fecha)
    canchas = obtener_canchas(id_actividad)
    reservas_confirmadas = obtener_reservas_confirmadas(canchas, fecha_parseada)
    recurrentes_activas = obtener_recurrentes_activas(canchas, fecha_parseada)
    filtrar_horarios_disponibles(canchas, reservas_confirmadas, recurrentes_activas, fecha_parseada)
  end

  def reservar(actividad_id, fecha, horario, usuario_id, tipo_reserva)
    verificar_reputacion_usuario(usuario_id)
    validar_reserva(actividad_id, fecha, horario)
    actividad = @repositorio_actividades.find(actividad_id)

    buscador_canchas = BuscadorCanchasDisponibles.new(
      @repositorio_canchas,
      @repositorio_reservas,
      @repositorio_reservas_recurrentes,
      fecha,
      actividad
    )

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

    cancelar_reservas_incompletas_en_cancha(cancha, fecha, horario) if tipo_reserva == Reserva::RESERVA_CERRADA
    crear_reserva(actividad_id, fecha, horario, usuario_id, cancha, tipo_reserva)
  end

  def obtener_reservas
    reservas = @repositorio_reservas.all
    actualizar_estado_asistencia_reservas(reservas)
    reservas
  end

  def obtener_reservas_de_usuario(usuario_id)
    reservas_usuario = @repositorio_reservas.find_by_usuario(usuario_id)
    actividades_ids = reservas_usuario.map(&:actividad_id).uniq
    actividades = actividades_ids.map { |id| @repositorio_actividades.find(id) }
    reservas_usuario_actividades = []
    reservas_usuario.each do |reserva|
      actividad = actividades.find { |a| a.id == reserva.actividad_id }
      reserva.actividad = actividad
      reservas_usuario_actividades << reserva
    end

    actualizar_estado_asistencia_reservas(reservas_usuario_actividades)
    reservas_usuario_actividades
  end

  def actualizar_reserva(reserva_id, nuevo_estado)
    reserva = @repositorio_reservas.find(reserva_id)
    reserva.modificar_estado(nuevo_estado)
    @repositorio_reservas.save(reserva)
    reserva
  end

  def confirmar_ausencia(reserva_id)
    reserva = @repositorio_reservas.find(reserva_id)
    raise FechaReservaFuturaError if reserva.turno.fecha > @proveedor_fecha.obtener_fecha_actual
    raise NoEsPosibleConfirmarAusencia unless reserva.estado == Reserva::ESTADO_CONFIRMADA || reserva.estado == Reserva::ESTADO_ASISTIDA

    reserva.modificar_estado(Reserva::ESTADO_AUSENTE)

    usuario = obtener_usuario(reserva.usuario_id)
    usuario.incrementar_ausencia(@proveedor_fecha.obtener_fecha_actual)

    @repositorio_usuarios.save(usuario)
    @repositorio_reservas.save(reserva)

    reserva
  end

  def cancelar_reserva(reserva_id)
    reserva = @repositorio_reservas.find(reserva_id)
    reserva.modificar_estado(Reserva::ESTADO_CANCELADA)
    @repositorio_reservas.save(reserva)
    reserva
  end

  def obtener_usuario(id_usuario)
    @repositorio_usuarios.find(id_usuario)
  rescue ObjectNotFound
    raise UsuarioNoEncontradoError
  end

  def obtener_usuario_por_username(username)
    @repositorio_usuarios.find_by_username(username)
  rescue ObjectNotFound
    raise UsuarioNoEncontradoError
  end

  def despenalizar_usuario(id_usuario)
    usuario = obtener_usuario(id_usuario)
    usuario.despenalizar
    @repositorio_usuarios.save(usuario)
    usuario
  end

  def obtener_reservas_abiertas(actividad_id)
    reservas_abiertas = @repositorio_reservas.find_by_actividad_id(actividad_id)
    actividad = @repositorio_actividades.find(actividad_id)
    reservas = []
    reservas_abiertas.each do |reserva|
      if reserva.tipo == Reserva::RESERVA_ABIERTA && reserva.estado == Reserva::ESTADO_INCOMPLETA
        reserva.actividad = actividad
        reservas << reserva
      end
    end
    reservas
  end

  def obtener_actividad_por_nombre(nombre)
    actividad = @repositorio_actividades.find_by_nombre(nombre)
    raise ActividadNoEncontradaError unless actividad

    actividad
  end

  def agregar_usuario_a_reserva_abierta(reserva_id, usuario_id)
    reserva = obtener_reserva(reserva_id)
    usuario = obtener_usuario(usuario_id)
    agregar_participante_a_reserva(reserva, usuario)
    actualizar_estado_reserva(reserva_id)
    reserva
  end

  def actualizar_estado_asistencia_reservas(reservas)
    fecha_actual = @proveedor_fecha.obtener_fecha_actual

    reservas.each do |reserva|
      if reserva.estado == Reserva::ESTADO_CONFIRMADA && reserva.turno.fecha < fecha_actual
        reserva.modificar_estado(Reserva::ESTADO_ASISTIDA, reserva.turno.fecha)
        @repositorio_reservas.save(reserva)
      end
    end
  end

  # ERAN PRIVADAS VERIFICAR REFACTOR
  def verificar_reputacion_usuario(usuario_id)
    usuario = obtener_usuario(usuario_id)
    raise UsuarioPenalizadoError if usuario.penalizado?
  end

  def actualizar_estado_reserva(reserva_id)
    reserva = obtener_reserva(reserva_id)
    actividad = obtener_actividad(reserva.actividad_id)
    cantidad_participantes = obtener_cantidad_de_participantes(reserva.id)
    reserva.modificar_estado(Reserva::ESTADO_CONFIRMADA) if cantidad_participantes == actividad.participantes && reserva.estado == Reserva::ESTADO_INCOMPLETA
    @repositorio_reservas.save(reserva)
    reserva
  end

  private

  def parsear_fecha(fecha)
    return fecha if fecha.is_a?(Date)

    Date.strptime(fecha, '%Y-%m-%d')
  end

  def obtener_dia_semana_es(fecha)
    dias_es = %w[domingo lunes martes miercoles jueves viernes sabado]
    dias_es[fecha.wday]
  end

  def obtener_canchas(id_actividad)
    @repositorio_canchas.find_by_actividad(id_actividad)
  end

  def obtener_reservas_confirmadas(canchas, fecha)
    reservas = @repositorio_reservas.find_by_fecha_cancha_ids(canchas.map(&:id), fecha)
    reservas.select { |r| r.estado == Reserva::ESTADO_CONFIRMADA }
  end

  def obtener_recurrentes_activas(canchas, fecha)
    dia_semana = obtener_dia_semana_es(fecha)
    recurrentes = @repositorio_reservas_recurrentes.find_by_dia_semana_y_canchas(dia_semana, canchas)
    recurrentes.select { |r| r.estado == ReservaRecurrente::ESTADO_ACTIVA }
  end

  def filtrar_horarios_disponibles(canchas, reservas_confirmadas, recurrentes_activas, fecha)
    horarios_validos(fecha).select do |horario|
      ocupadas = reservas_confirmadas.count { |r| r.horario == horario } +
                 recurrentes_activas.count { |r| r.horario == horario }
      ocupadas < canchas.size
    end
  end

  def obtener_reserva(reserva_id)
    @repositorio_reservas.find(reserva_id)
  rescue ObjectNotFound
    raise ReservaNoEncontradaError
  end

  def aumentar_reservas_totales(usuario_id)
    usuario = obtener_usuario(usuario_id)
    usuario.reputacion_reservas_totales += 1
    @repositorio_usuarios.save(usuario)
    usuario
  end

  def validar_actividad_existente(id_actividad)
    @repositorio_actividades.find(id_actividad)
  rescue ObjectNotFound
    raise ActividadNoEncontradaError
  end

  def horarios_validos(_fecha)
    horarios = []
    (HORA_APERTURA..HORA_CIERRE).each do |hora|
      horarios << "#{hora.to_s.rjust(2, '0')}:00"
    end

    horarios
  end

  def validar_reserva(actividad_id, fecha, horario)
    validar_actividad_existente(actividad_id)
    raise HorarioNoDisponibleError unless horarios_validos(fecha).include?(horario)
  end

  def cancelar_reservas_incompletas_en_cancha(cancha, fecha, horario)
    @repositorio_reservas.find_by_fecha_horario_cancha_ids([cancha.id], fecha, horario).each do |reserva|
      next unless reserva.estado == Reserva::ESTADO_INCOMPLETA

      reserva.modificar_estado(Reserva::ESTADO_CANCELADA)
      @repositorio_reservas.save(reserva)
    end
  end

  def crear_reserva(actividad_id, fecha, horario, usuario_id, cancha, tipo)
    reserva = ReservaFactory.crear(tipo, actividad_id, Turno.new(horario, fecha), usuario_id, cancha.id)
    @repositorio_reservas.save(reserva)
    aumentar_reservas_totales(usuario_id)
    participante = obtener_usuario(usuario_id)
    agregar_participante_a_reserva(reserva, participante)
    reserva
  end
  # rubocop:enable Metrics/ParameterLists

  def agregar_participante_a_reserva(reserva, participante)
    participante_reserva = ParticipanteReserva.new(nil, reserva:, participante:)
    @repositorio_participante_reserva.save(participante_reserva)
  end

  def obtener_actividad(actividad_id)
    @repositorio_actividades.find(actividad_id)
  rescue ObjectNotFound
    raise ActividadNoEncontradaError
  end

  def obtener_cantidad_de_participantes(reserva_id)
    participantes_reserva = @repositorio_participante_reserva.find_by_reserva(reserva_id)
    participantes_reserva.size
  end

  def actualizar_estado_penalizacion_usuarios
    fecha_actual = @proveedor_fecha.obtener_fecha_actual
    usuarios = @repositorio_usuarios.all

    usuarios.each do |usuario|
      next unless usuario.penalizado? && usuario.fin_penalizacion <= fecha_actual

      usuario.despenalizar
      @repositorio_usuarios.save(usuario)
    end
  end
end
# rubocop:enable Metrics/ClassLength
