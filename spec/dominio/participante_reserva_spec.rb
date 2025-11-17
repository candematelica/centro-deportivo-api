require 'spec_helper'
require_relative '../../dominio/participante_reserva'
require_relative '../../dominio/reserva'
require_relative '../../dominio/turno'

describe ParticipanteReserva do
  it 'crea una instancia de ParticipanteReserva' do
    reserva = ReservaFactory.crear(Reserva::RESERVA_ABIERTA, 1, Turno.new('10:00', Date.new(2025, 1, 9)), 1, 1)
    participante = Usuario.new('agustin', 'Agustin', 'agustin123', 1, 10, 8, Date.new(2024, 12, 31))
    participantes_reserva = described_class.new(reserva:, participante:)
    expect(participantes_reserva).to have_attributes(reserva:, participante:)
  end
end
