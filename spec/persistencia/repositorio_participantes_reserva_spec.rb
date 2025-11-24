require 'integration_helper'
require_relative '../../dominio/participante_reserva'
require_relative '../../persistencia/repositorio_participantes_reserva'
require_relative '../../persistencia/repositorio_reservas'
require_relative '../../persistencia/repositorio_usuarios'
require_relative '../../dominio/reserva'
require_relative '../../dominio/usuario'

describe RepositorioParticipantesReserva, integration: true do
  let(:repositorio_usuarios) { RepositorioUsuarios.new }
  let(:repositorio_actividades) { RepositorioActividades.new }
  let(:repositorio_reservas) { RepositorioReservas.new(repositorio_actividades) }
  let(:repositorio) { described_class.new(repositorio_usuarios, repositorio_reservas) }
  let(:actividad) { Actividad.new('Futbol', 10, 500) }

  before(:each) do
    repositorio_actividades.save(actividad)
  end

  it 'deberia guardar y asignar id si el participante de la reserva es nuevo' do
    reserva = ReservaFactory.crear(ReservaAbierta::TIPO, actividad, Turno.new('10:00', Date.today), 1, 1)
    repositorio_reservas.save(reserva)
    participante = Usuario.new('testuser@example.com', 'Test User', 'testuser')
    repositorio_usuarios.save(participante)
    participante_reserva = ParticipanteReserva.new(reserva:, participante:)
    repositorio.save(participante_reserva)
    expect(participante_reserva.id).not_to be_nil
  end

  it 'find_by_reserva deberia recuperar los participantes de una reserva' do
    reserva = ReservaFactory.crear(ReservaAbierta::TIPO, actividad, Turno.new('11:00', Date.today), 1, 1)
    repositorio_reservas.save(reserva)
    [['user1@example.com', 'User One', 'user1'], ['user2@example.com', 'User Two', 'user2']].each do |email, nombre, username|
      usuario = Usuario.new(email, nombre, username)
      repositorio_usuarios.save(usuario)
      repositorio.save(ParticipanteReserva.new(reserva:, participante: usuario))
    end
    expect(repositorio.find_by_reserva(reserva.id).size).to eq(2)
  end

  it 'find_by_usuario deberia recuperar las reservas de un participante' do
    reserva = ReservaFactory.crear(ReservaAbierta::TIPO, actividad, Turno.new('11:00', Date.today), 2, 1)
    repositorio_reservas.save(reserva)
    usuario = Usuario.new('user1@example.com', 'User One', 'user1')
    repositorio_usuarios.save(usuario)
    repositorio.save(ParticipanteReserva.new(reserva:, participante: usuario))
    reservas_encontradas = repositorio.find_by_usuario(usuario.id)
    expect(reservas_encontradas.size).to eq(1)
  end
end
