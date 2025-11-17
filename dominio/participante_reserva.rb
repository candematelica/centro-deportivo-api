class ParticipanteReserva
  attr_accessor :reserva, :participante, :id, :created_on, :updated_on

  def initialize(id = nil, reserva:, participante:)
    @id = id
    @reserva = reserva
    @participante = participante
  end
end
