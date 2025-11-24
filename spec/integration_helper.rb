# rubocop:disable all
require 'spec_helper'
require_relative '../config/configuration'

RSpec.configure do |config|
  config.before :suite do
    DB = Configuration.db
    Sequel.extension :migration
    logger = Configuration.logger
    db = Configuration.db
    db.loggers << logger
    Sequel::Migrator.run(db, 'db/migrations')
  end

  config.after :each do
    repositorio_usuarios = RepositorioUsuarios.new
    repositorio_usuarios.delete_all

    repositorio_actividades = RepositorioActividades.new
    repositorio_actividades.delete_all

    repositorio_canchas = RepositorioCanchas.new
    repositorio_canchas.delete_all

    repositorio_reservas = RepositorioReservas.new(repositorio_actividades)
    repositorio_reservas.delete_all

    repositorio_reservas_recurrentes = RepositorioReservasRecurrentes.new(repositorio_usuarios, repositorio_actividades)
    repositorio_reservas_recurrentes.delete_all

    repositorio_participantes_reserva = RepositorioParticipantesReserva.new(repositorio_usuarios, repositorio_reservas)
    repositorio_participantes_reserva.delete_all

    repositorio_notificaciones = RepositorioNotificaciones.new(repositorio_usuarios, repositorio_reservas)
    repositorio_notificaciones.delete_all
  end
end
