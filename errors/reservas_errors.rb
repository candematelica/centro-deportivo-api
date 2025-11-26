require_relative 'base'

class HorarioNoDisponibleError < CentroDeportivoError; end

class CondicionClimaticaNoAptaParaReservaError < CentroDeportivoError; end

class ReservaSolapadaError < CentroDeportivoError; end

class FechaNoValidaError < CentroDeportivoError; end

class HorarioNoValidoError < CentroDeportivoError; end

class DiaNoHabilitadoError < FechaNoValidaError; end
