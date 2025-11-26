require_relative '../../proveedor/proveedor_pronostico_clima_weather_api'
require 'webmock/rspec'

def stub_weather_api_forecast_response(token, status, turno, codigo_condicion)
  stub_request(:get, "http://api.weatherapi.com/v1/forecast.json?key=#{token}&q=-34.603722,-58.381592&days=14&aqi=no&alerts=no").to_return(
    status:,
    body: {
      forecast: {
        # Debido a que el proveedor devuelve todos los pronósticos horarios,
        # para el propósito de este stub solo nos interesa incluir el turno solicitado.
        forecastday: [
          {
            date: turno.fecha.to_s,
            hour: [
              {
                time: "#{turno.fecha} #{turno.horario}",
                condition: {
                  code: codigo_condicion
                }
              }
            ]
          }
        ]
      }
    }.to_json,
    headers: { 'Content-Type' => 'application/json' }
  )
end

def stub_weather_api_forecast_response_failure(token, status)
  stub_request(:get, "http://api.weatherapi.com/v1/forecast.json?key=#{token}&q=-34.603722,-58.381592&days=14&aqi=no&alerts=no").to_return(
    status:,
    body: '',
    headers: { 'Content-Type' => 'application/json' }
  )
end

describe ProveedorPronosticoClimaWeatherApi do
  let(:token_api) { 'token_de_ejemplo' }
  let(:logger) do
    instance_double('SemanticLogger::Logger', debug: nil, info: nil, warn: nil, error: nil, fatal: nil)
  end
  let(:proveedor) { described_class.new(token_api, logger) }

  describe 'obtener_pronostico' do
    it 'debería lanzar NoSePudoObtenerPronosticoError si la respuesta es distinta de 200' do
      stub_weather_api_forecast_response_failure(token_api, 500)
      turno = Turno.new('14:00', Date.today)

      expect do
        proveedor.obtener_pronostico(turno)
      end.to raise_error(NoSePudoObtenerPronosticoError)
    end

    it 'debería devolver el pronóstico apto para el turno dado', :aggregate_failures do
      turno = Turno.new('14:00', Date.today)

      [1000, 1003, 1006].each do |codigo|
        stub_weather_api_forecast_response(token_api, 200, turno, codigo)

        pronostico = proveedor.obtener_pronostico(turno)
        expect(pronostico).to be_instance_of(PronosticoClimaApto)
      end
    end

    it 'debería devolver el pronóstico no apto para el turno dado', :aggregate_failures do
      turno = Turno.new('14:00', Date.today)

      [1183, 1186, 1189, 1192, 1195].each do |codigo|
        stub_weather_api_forecast_response(token_api, 200, turno, codigo)

        pronostico = proveedor.obtener_pronostico(turno)
        expect(pronostico).to be_instance_of(PronosticoClimaNoApto)
      end
    end
  end
end
