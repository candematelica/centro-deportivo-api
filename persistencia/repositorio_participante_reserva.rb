require_relative './abstract_repository'

class RepositorioParticipanteReserva < AbstractRepository
  self.table_name = :participantes_reserva
  self.model_class = 'ParticipanteReserva'

  protected

  def load_object(a_hash)
    ParticipanteReserva.new(a_hash[:reserva_id], a_hash[:participantes_id])
  end

  def changeset(participantes_reserva)
    {
      reserva_id: participantes_reserva.reserva_id,
      participantes_id: participantes_reserva.participantes_id
    }
  end
end
