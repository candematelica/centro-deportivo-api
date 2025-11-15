class Usuario
  REPUTACION_INICIAL = 5

  attr_reader :email, :updated_on, :created_on, :nombre, :username
  attr_accessor :id, :reputacion_reservas_totales, :reputacion_reservas_ausentes

  # rubocop:disable Metrics/ParameterLists
  def initialize(email, nombre, username, id = nil, reputacion_reservas_totales = 0, reputacion_reservas_ausentes = 0)
    @email = email
    @nombre = nombre
    @username = username
    @id = id
    @reputacion_reservas_totales = reputacion_reservas_totales
    @reputacion_reservas_ausentes = reputacion_reservas_ausentes
  end
  # rubocop:enable Metrics/ParameterLists

  def reputacion
    return REPUTACION_INICIAL if @reputacion_reservas_totales.zero? || @reputacion_reservas_ausentes.zero?

    porcentaje_ausencias = 100 - (@reputacion_reservas_ausentes.to_f * 100 / @reputacion_reservas_totales.to_f)

    (porcentaje_ausencias * 0.04 + 1).round(2)
  end
end
