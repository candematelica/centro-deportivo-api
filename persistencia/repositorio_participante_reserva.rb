require_relative './abstract_repository'

class RepositorioParticipanteReserva < AbstractRepository
  self.table_name = :participantes_reserva
  self.model_class = 'ParticipanteReserva'

  def find_by_reserva(reserva_id)
    found_records = dataset.where(reserva_id:).all
    load_collection(found_records)
  end

  def find_by_usuario(participantes_id)
    found_records = dataset.where(participantes_id:).all
    load_collection(found_records)
  end

  protected

  def load_object(a_hash)
    # Crea objetos stub con solo ID - el dominio puede enriquecerlos después si necesita
    reserva = Reserva.new(a_hash[:reserva_id], nil, nil, nil)
    participante = Usuario.new(a_hash[:participante_id], nil, nil, nil)
    ParticipanteReserva.new(a_hash[:id], reserva:, participante:)
  end

  def changeset(participantes_reserva)
    {
      reserva_id: participantes_reserva.reserva.id,
      participantes_id: participantes_reserva.participante.id
    }
  end
end
