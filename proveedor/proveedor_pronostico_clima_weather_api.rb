require 'faraday'
require_relative '../dominio/pronostico_clima'
require_relative '../errors/pronostico_errors'

class ProveedorPronosticoClimaWeatherApi
  LAT = -34.603722
  LON = -58.381592
  # Más información sobre los códigos de condición en:
  # https://www.weatherapi.com/docs/conditions.json
  CODIGOS_CONDICION_LLUVIA = [1180, 1183, 1186, 1189, 1117, 1273, 1276, 1192, 1195].freeze
  CODIGOS_CONDICION_LLOVIZNA = [1150, 1153, 1168, 1171, 1072].freeze

  def initialize(token_api)
    @token_api = token_api
  end

  def obtener_pronostico(turno)
    response = Faraday.get("http://api.weatherapi.com/v1/forecast.json?key=#{@token_api}&q=#{LAT},#{LON}&days=7&aqi=no&alerts=no")
    raise NoSePudoObtenerPronosticoError if response.status != 200

    obtener_pronostico_de_respuesta(JSON.parse(response.body, symbolize_names: true), turno)
  end

  private

  def obtener_pronostico_de_respuesta(response_json, turno)
    pronostico_diario = response_json[:forecast][:forecastday].find { |dia| Date.parse(dia[:date]) == Date.today }
    pronostico_horario = pronostico_diario[:hour].find { |hora| hora[:time].split(' ')[1] == turno.horario }

    obtener_pronostico_con_condicion_code(pronostico_horario[:condition][:code])
  end

  def obtener_pronostico_con_condicion_code(condicion_code)
    case condicion_code
    when *CODIGOS_CONDICION_LLUVIA, *CODIGOS_CONDICION_LLOVIZNA
      PronosticoClimaNoApto.new
    else
      PronosticoClimaApto.new
    end
  end
end
