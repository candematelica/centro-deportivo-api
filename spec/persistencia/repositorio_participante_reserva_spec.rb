require 'integration_helper'
require_relative '../../dominio/participante_reserva'
require_relative '../../persistencia/repositorio_participante_reserva'

describe RepositorioParticipanteReserva, integration: true do
  let(:repositorio) { described_class.new }

  it 'deberia guardar y asignar id si el participante de la reserva es nuevo' do
    participante_reserva = ParticipanteReserva.new(reserva_id: 1, participantes_id: 42)
    repositorio.save(participante_reserva)
    expect(participante_reserva.id).not_to be_nil
  end
end
