class ParticipanteReserva
  attr_accessor :reserva, :participante, :id, :created_on, :updated_on
# TODO:
# Esta clase se podria integrar dentre la clase Reserva, ya que su unica funcion es
# relacionar un usuario con una reserva. De esta forma se simplificaria el modelo.
  def initialize(id = nil, reserva:, participante:)
    @id = id
    @reserva = reserva
    @participante = participante
  end
end
