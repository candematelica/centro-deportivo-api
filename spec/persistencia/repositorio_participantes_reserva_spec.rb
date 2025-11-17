require 'integration_helper'
require_relative '../../dominio/participantes_reserva'
require_relative '../../persistencia/repositorio_participantes_reserva'

describe RepositorioParticipantesReserva, integration: true do
  let(:repositorio) { described_class.new }

  it 'deberia guardar y asignar id si el participante de la reserva es nuevo' do
    participantes_reserva = ParticipantesReserva.new(reserva_id: 1, participantes_id: 42)
    repositorio.save(participantes_reserva)
    expect(participantes_reserva.id).not_to be_nil
  end
end
