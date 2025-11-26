# rubocop:disable all
ENV['APP_MODE'] = 'test'
require 'rack/test'
require 'rspec/expectations'
require 'faraday'

IS_ACCEPTANCE = !(ENV['TARGET_HOST'].nil?)

# If TARGET_HOST is provided, we will target that host instead of running the app locally
if not IS_ACCEPTANCE
  require_relative '../../app.rb'

  DB = Configuration.db
  Sequel.extension :migration
  logger = Configuration.logger
  db = Configuration.db
  db.loggers << logger
  Sequel::Migrator.run(db, 'db/migrations')

  include Rack::Test::Methods
  def app
    Sinatra::Application
  end
else
  puts "Running acceptance tests against #{ENV['TARGET_HOST']}"
end

def faraday
  if IS_ACCEPTANCE
    Faraday.new(url: ENV['TARGET_HOST'], headers: {
      'Authorization' => "Bearer #{ENV['AUTH_TOKEN']}"
    })
  else
    Faraday
  end
end

def reset_acceptance
  response = faraday.post('test/reset/acceptance')
  raise StandardError, "Error resetting acceptance test data: #{response.status} - #{response.body}" unless response.status == 200
  response = faraday.delete('test/proveedores/fecha')
  raise StandardError, "Error resetting acceptance test data: #{response.status} - #{response.body}" unless response.status == 200
  # Preconfiguro alguna fecha cualquiera para que se habilite el proveedor de test
  # en caso de estar habilitado el real
  response = faraday.post("/test/proveedores/pronostico-clima", {
    fecha: "2025-11-01",
    horario: "10:00",
    apto: true
  }.to_json, { 'CONTENT_TYPE' => 'application/json' })
  raise StandardError, "Error setting up acceptance test data: #{response.status} - #{response.body}" unless response.status == 201
end

BeforeAll do
  if IS_ACCEPTANCE
    reset_acceptance
  end
end

After do |_scenario|
  # Debido a que partimos de una base no preparada para
  # limpiar datos específicos de cada test (en lugar de limpiar todo),
  # encontramos más ideal implementar una nueva limpieza parcial
  # especificamente para tests de aceptación en pipeline,
  # para evitar estar matando siempre toda la db.
  # Manteniendo el comportamiento anterior para tests locales.
  if IS_ACCEPTANCE
    reset_acceptance
  else
    faraday.post('reset')
  end
end

AfterAll do
  if IS_ACCEPTANCE
    response = faraday.delete("/test/proveedores/pronostico-clima")
    raise StandardError, "Error setting up acceptance test data: #{response.status} - #{response.body}" unless response.status == 200
  end
end