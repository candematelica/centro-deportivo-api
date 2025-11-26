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

# TODO: Esta clase fue nuestro sistema inicial, creció mucho y pendiente de refactorizar
# a Use Cases + Servicios. Las nuevas funcionalidades fueron implementadas como casos de usos.
# rubocop:disable Metrics/ClassLength
class CentroDeportivo
  # TODO: Estas constantes se planean extraerse en una configuración externa
  # via archivos ENV.
  HORA_APERTURA = 8
  HORA_CIERRE = 22
  RANGO_DIAS_RESERVA = 7

  # rubocop:disable Metrics/ParameterLists
  def initialize(repositorio_usuarios, repositorio_actividades, repositorio_canchas, proveedor_fecha, repositorio_reservas, repositorio_participantes_reserva, repositorio_reservas_recurrentes)
    @repositorio_usuarios = repositorio_usuarios
    @repositorio_actividades = repositorio_actividades
    @repositorio_canchas = repositorio_canchas
    @proveedor_fecha = proveedor_fecha
    @repositorio_reservas = repositorio_reservas
    @repositorio_participantes_reserva = repositorio_participantes_reserva
    @repositorio_reservas_recurrentes = repositorio_reservas_recurrentes
  end

  # rubocop:enable Metrics/ParameterLists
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

    fechas = []
    fecha = fecha_actual

    while fechas.size < RANGO_DIAS_RESERVA
      fechas << fecha if (1..5).cover?(fecha.wday)
      fecha += 1
    end

    fechas
  end

  def obtener_participantes_de_reserva(reserva_id)
    participantes_reserva = @repositorio_participantes_reserva.find_by_reserva(reserva_id)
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

  def obtener_reservas
    reservas = @repositorio_reservas.all
    actualizar_estado_asistencia_reservas(reservas)
    reservas
  end

  def obtener_reservas_de_usuario(usuario_id)
    reservas_usuario = @repositorio_reservas.find_by_usuario(usuario_id)

    actualizar_estado_asistencia_reservas(reservas_usuario)
    reservas_usuario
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
      if reserva.tipo == ReservaAbierta::TIPO && reserva.estado == Reserva::ESTADO_INCOMPLETA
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

  def actualizar_estado_asistencia_reservas(reservas)
    fecha_actual = @proveedor_fecha.obtener_fecha_actual

    reservas.each do |reserva|
      if reserva.estado == Reserva::ESTADO_CONFIRMADA && reserva.turno.fecha < fecha_actual
        reserva.modificar_estado(Reserva::ESTADO_ASISTIDA, reserva.turno.fecha)
        @repositorio_reservas.save(reserva)
      end
    end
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

  def validar_actividad_existente(id_actividad)
    @repositorio_actividades.find(id_actividad)
  rescue ObjectNotFound
    raise ActividadNoEncontradaError
  end

  # TODO: No resulta apropiado generar horarios como strings formateados, debería
  # refactorizarse una clase Horario o adentro de Turno/TurnoRecurrente.
  def horarios_validos(fecha)
    proveedor_hora = normalize_proveedor_hora_actual
    fecha_actual = @proveedor_fecha.obtener_fecha_actual

    horas = (HORA_APERTURA..HORA_CIERRE).to_a

    if fecha == fecha_actual && proveedor_hora.is_a?(Time)
      horas = horas.select do |h|
        Time.new(fecha.year, fecha.month, fecha.day, h, 0) >= proveedor_hora
      end
    end

    horas.map { |h| format('%02d:00', h) }
  end

  def normalize_proveedor_hora_actual
    hora = @proveedor_fecha.obtener_hora_actual
    hora.respond_to?(:to_time) && !hora.is_a?(Time) ? hora.to_time : hora
  end

  def obtener_actividad(actividad_id)
    @repositorio_actividades.find(actividad_id)
  rescue ObjectNotFound
    raise ActividadNoEncontradaError
  end

  def obtener_cantidad_de_participantes(reserva_id)
    participantes_reserva = @repositorio_participantes_reserva.find_by_reserva(reserva_id)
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
