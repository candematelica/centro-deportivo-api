require 'integration_helper'
require_relative '../../dominio/participante_reserva'
require_relative '../../persistencia/repositorio_participante_reserva'
require_relative '../../persistencia/repositorio_reservas'
require_relative '../../dominio/reserva'
require_relative '../../dominio/usuario'

describe RepositorioParticipanteReserva, integration: true do
  let(:repositorio) { described_class.new }
  let(:repositorio_reservas) { RepositorioReservas.new }

  it 'deberia guardar y asignar id si el participante de la reserva es nuevo' do
    reserva = ReservaFactory.crear(Reserva::RESERVA_CERRADA, 1, Turno.new('10:00', Date.today), 1, 1)
    repositorio_reservas.save(reserva)
    participante = Usuario.new(42, 'testuser', 'Test User', 'testuser@example.com')
    participante_reserva = ParticipanteReserva.new(reserva:, participante:)
    repositorio.save(participante_reserva)
    expect(participante_reserva.id).not_to be_nil
  end

  it 'find_by_reserva deberia recuperar los participantes de una reserva' do
    reserva = ReservaFactory.crear(Reserva::RESERVA_ABIERTA, 1, Turno.new('11:00', Date.today), 1, 1)
    repositorio_reservas.save(reserva)
    participante_reserva1 = ParticipanteReserva.new(reserva:, participante: Usuario.new(43, 'user1', 'User One', 'user1@example.com'))
    participante_reserva2 = ParticipanteReserva.new(reserva:, participante: Usuario.new(44, 'user2', 'User Two', 'user2@example.com'))
    repositorio.save(participante_reserva1)
    repositorio.save(participante_reserva2)
    participantes = repositorio.find_by_reserva(reserva.id)
    expect(participantes.size).to eq(2)
    expect(participantes.map(&:id)).to contain_exactly(participante_reserva1.id, participante_reserva2.id)
  end

  it 'find_by_usuario deberia recuperar las reservas de un participante' do
    reserva = ReservaFactory.crear(Reserva::RESERVA_ABIERTA, 1, Turno.new('11:00', Date.today), 2, 1)
    repositorio_reservas.save(reserva)
    repositorio.save(ParticipanteReserva.new(reserva:, participante: Usuario.new('user1@example.com', 'user1', 'User One', 1)))

    reservas_encontradas = repositorio.find_by_usuario('1')

    expect(reservas_encontradas.size).to eq(1)
  end
end
