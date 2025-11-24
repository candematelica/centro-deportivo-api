class Usuario
  attr_reader :email, :nombre, :username
  attr_accessor :id, :reputacion, :updated_on, :created_on, :telegram_chat_id

  def initialize(email, nombre, username)
    @email = email
    @nombre = nombre
    @username = username
    @reputacion = Reputacion.new
  end

  # TODO: Los siguientes métodos fueron movidos a la clase Reputacion para una mejor modularidad,
  # analizar eliminarlos y actualizar los llamados en donde sea necesario.
  def penalizado?
    @reputacion.penalizado?
  end

  def resetear_penalizacion_si_expiro(fecha_actual)
    despenalizar if penalizado? && !sigue_penalizado?(fecha_actual)
  end

  def sigue_penalizado?(fecha_actual)
    return false unless @reputacion.fin_penalizacion

    fecha_actual < @reputacion.fin_penalizacion
  end

  def despenalizar
    @reputacion.reiniciar
  end

  def incrementar_ausencia(fecha_actual)
    @reputacion.incrementar_ausencia(fecha_actual)
  end

  def actualizar_fin_penalizacion(nueva_fecha)
    @reputacion.fin_penalizacion = nueva_fecha
  end
end

class Reputacion
  REPUTACION_INICIAL = 5
  REPUTACION_PENALIZACION = 3.8
  PENALIZACION_DURACION_DIAS = 30

  attr_accessor :fin_penalizacion, :reservas_totales, :reservas_ausentes

  def initialize(reservas_totales = 0, reservas_ausentes = 0, fin_penalizacion = nil)
    @reservas_totales = reservas_totales || 0
    @reservas_ausentes = reservas_ausentes || 0
    @fin_penalizacion = fin_penalizacion
  end

  def puntaje
    return REPUTACION_INICIAL if @reservas_totales.zero? || @reservas_ausentes.zero?

    porcentaje_ausencias = 100 - (@reservas_ausentes.to_f * 100 / @reservas_totales.to_f)

    (porcentaje_ausencias * 0.04 + 1).round(2)
  end

  def penalizado?
    puntaje < REPUTACION_PENALIZACION
  end

  def reiniciar
    @reservas_totales = 0
    @reservas_ausentes = 0
    @fin_penalizacion = nil
  end

  def incrementar_ausencia(fecha_actual)
    @reservas_ausentes += 1

    # esta validación es utilizada cuando un administrador despenaliza un usuario
    # para evitar división por cero en el cálculo de reputación
    @reservas_totales += 1 if @reservas_totales == 0

    @fin_penalizacion = fecha_actual + PENALIZACION_DURACION_DIAS if penalizado?
  end
end
