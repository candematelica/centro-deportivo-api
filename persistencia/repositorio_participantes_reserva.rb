require_relative './abstract_repository'

class RepositorioParticipantesReserva < AbstractRepository
  self.table_name = :participantes_reserva
  self.model_class = 'ParticipanteReserva'

  def initialize(repositorio_usuarios, repositorio_reservas)
    super()
    @repositorio_usuarios = repositorio_usuarios
    @repositorio_reservas = repositorio_reservas
  end

  def find_by_reserva(reserva_id)
    found_records = dataset.where(reserva_id:).all
    load_collection(found_records)
  end

  def find_by_usuario(participante_id)
    found_records = dataset.where(participante_id:).all
    load_collection(found_records)
  end

  protected

  def load_object(a_hash)
    participante = @repositorio_usuarios.find(a_hash[:participante_id])
    reserva = @repositorio_reservas.find(a_hash[:reserva_id])

    ParticipanteReserva.new(
      a_hash[:id],
      reserva:,
      participante:
    )
  end

  def changeset(participante_reserva)
    {
      reserva_id: participante_reserva.reserva.id,
      participante_id: participante_reserva.participante.id
    }
  end
end
