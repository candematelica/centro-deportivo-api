class Usuario
  REPUTACION_INICIAL = 5
  REPUTACION_PENALIZACION = 3.8
  PENALIZACION_DURACION_DIAS = 30

  attr_reader :email, :updated_on, :created_on, :nombre, :username
  attr_accessor :id, :reputacion_reservas_totales, :reputacion_reservas_ausentes, :fin_penalizacion

  # rubocop:disable Metrics/ParameterLists
  def initialize(email, nombre, username, id = nil, reputacion_reservas_totales = 0, reputacion_reservas_ausentes = 0, fin_penalizacion = nil)
    @email = email
    @nombre = nombre
    @username = username
    @id = id
    @reputacion_reservas_totales = reputacion_reservas_totales || 0
    @reputacion_reservas_ausentes = reputacion_reservas_ausentes || 0
    @fin_penalizacion = fin_penalizacion
  end
  # rubocop:enable Metrics/ParameterLists

  def reputacion
    return REPUTACION_INICIAL if @reputacion_reservas_totales.zero? || @reputacion_reservas_ausentes.zero?

    porcentaje_ausencias = 100 - (@reputacion_reservas_ausentes.to_f * 100 / @reputacion_reservas_totales.to_f)

    (porcentaje_ausencias * 0.04 + 1).round(2)
  end

  def penalizado?
    reputacion < REPUTACION_PENALIZACION
  end

  def resetear_penalizacion_si_expiro(fecha_actual)
    despenalizar if penalizado? && !sigue_penalizado?(fecha_actual)
  end

  def sigue_penalizado?(fecha_actual)
    return false unless @fin_penalizacion

    fecha_actual < @fin_penalizacion
  end

  def despenalizar
    @reputacion_reservas_totales = 0
    @reputacion_reservas_ausentes = 0
    @fin_penalizacion = nil
  end

  def incrementar_ausencia(fecha_actual)
    @reputacion_reservas_ausentes += 1
    # esta validación es utilizada cuando un administrador despenaliza un usuario
    # para evitar división por cero en el cálculo de reputación
    @reputacion_reservas_totales += 1 if @reputacion_reservas_totales == 0

    @fin_penalizacion = fecha_actual + PENALIZACION_DURACION_DIAS if penalizado?
  end

  def actualizar_fin_penalizacion(nueva_fecha)
    @fin_penalizacion = nueva_fecha
  end
end
