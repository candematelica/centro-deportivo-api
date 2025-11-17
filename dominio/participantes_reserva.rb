class ParticipantesReserva
  attr_accessor :reserva_id, :participantes_id, :id, :created_on, :updated_on

  def initialize(id = nil, reserva_id:, participantes_id:)
    @id = id
    @reserva_id = reserva_id
    @participantes_id = participantes_id
  end
end
