# rubocop:disable all
ENV['APP_MODE'] = 'test'
require 'rack/test'
require 'rspec/expectations'
require 'faraday'

# If TARGET_HOST is provided, we will target that host instead of running the app locally
if ENV['TARGET_HOST'].nil?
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
end

def faraday
  if ENV['TARGET_HOST'].nil?
    Faraday
  else
    Faraday.new(url: ENV['TARGET_HOST'])
  end
end

After do |_scenario|
  if ENV['TARGET_HOST'].nil?
    faraday.post('/reset')
  end
end
