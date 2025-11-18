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
  def initialize(repositorio_usuarios, repositorio_actividades, repositorio_canchas, proveedor_fecha, repositorio_reservas, repositorio_participante_reserva)
    @repositorio_usuarios = repositorio_usuarios
    @repositorio_actividades = repositorio_actividades
    @repositorio_canchas = repositorio_canchas
    @proveedor_fecha = proveedor_fecha
    @repositorio_reservas = repositorio_reservas
    @repositorio_participante_reserva = repositorio_participante_reserva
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

    canchas_ids = @repositorio_canchas.find_by_actividad(id_actividad).map(&:id)
    reservas_existentes = @repositorio_reservas.find_by_fecha_cancha_ids(canchas_ids, fecha)
    reservas_confirmadas = reservas_existentes.select { |reserva| reserva.estado == Reserva::ESTADO_CONFIRMADA }

    horarios_disponibles = []
    horarios_validos(fecha).each do |horario|
      next if reservas_confirmadas.count { |reserva| reserva.horario == horario } >= canchas_ids.size

      horarios_disponibles << horario
    end

    horarios_disponibles
  end

  def reservar(actividad_id, fecha, horario, usuario_id, tipo_reserva)
    verificar_reputacion_usuario(usuario_id)
    validar_reserva(actividad_id, fecha, horario)
    cancha_disponible_id = obtener_cancha_disponible(actividad_id, fecha, horario)
    crear_reserva(actividad_id, fecha, horario, usuario_id, cancha_disponible_id, tipo_reserva)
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

  def obtener_cancha_disponible(actividad_id, fecha, horario)
    canchas_ids = @repositorio_canchas.find_by_actividad(actividad_id).map(&:id)
    fecha_parseada = Date.parse(fecha)
    reservas_existentes = @repositorio_reservas.find_by_fecha_horario_cancha_ids(canchas_ids, fecha_parseada, horario)

    reservas_confirmadas, reservas_incompletas = clasificar_reservas(reservas_existentes)

    raise HorarioNoDisponibleError if reservas_confirmadas.size >= canchas_ids.size

    obtener_cancha_libre_o_cancelar_incompleta(canchas_ids, reservas_confirmadas, reservas_incompletas)
  end

  def clasificar_reservas(reservas_existentes)
    confirmadas = reservas_existentes.select { |reserva| reserva.estado == Reserva::ESTADO_CONFIRMADA }
    incompletas = reservas_existentes.select { |reserva| reserva.estado == Reserva::ESTADO_INCOMPLETA }
    [confirmadas, incompletas]
  end

  def obtener_cancha_libre_o_cancelar_incompleta(canchas_ids, reservas_confirmadas, reservas_incompletas)
    cancha_libre = buscar_cancha_completamente_libre(canchas_ids, reservas_confirmadas, reservas_incompletas)

    return cancha_libre if cancha_libre

    buscar_cancha_con_reserva_incompleta(canchas_ids, reservas_confirmadas, reservas_incompletas)
  end

  def buscar_cancha_completamente_libre(canchas_ids, reservas_confirmadas, reservas_incompletas)
    (canchas_ids - reservas_confirmadas.map(&:cancha_id) - reservas_incompletas.map(&:cancha_id)).first
  end

  def buscar_cancha_con_reserva_incompleta(canchas_ids, reservas_confirmadas, reservas_incompletas)
    cancha_libre = (canchas_ids - reservas_confirmadas.map(&:cancha_id)).first
    cancelar_reserva_incompleta_en_cancha(cancha_libre, reservas_incompletas) if cancha_libre
    cancha_libre
  end

  def cancelar_reserva_incompleta_en_cancha(cancha_id, reservas_incompletas)
    reserva_a_cancelar = reservas_incompletas.find { |reserva| reserva.cancha_id == cancha_id }
    return unless reserva_a_cancelar

    reserva_a_cancelar.modificar_estado(Reserva::ESTADO_CANCELADA)
    @repositorio_reservas.save(reserva_a_cancelar)
  end

  def crear_reserva(actividad_id, fecha, horario, usuario_id, cancha_id, tipo)
    turno = Turno.new(horario, fecha)
    reserva = ReservaFactory.crear(tipo, actividad_id, turno, usuario_id, cancha_id)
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
