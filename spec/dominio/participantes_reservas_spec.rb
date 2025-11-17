require 'spec_helper'
require_relative '../../dominio/participantes_reserva'

describe ParticipantesReserva do
  it 'crea una instancia de ParticipantesReserva' do
    reserva_id = 10
    participantes_id = 42
    participantes_reserva = described_class.new(reserva_id:, participantes_id:)
    expect(participantes_reserva).to have_attributes(reserva_id:, participantes_id:)
  end
end
