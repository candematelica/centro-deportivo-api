require_relative './abstract_repository'

class RepositorioReservasRecurrentes < AbstractRepository
  self.table_name = :reservas_recurrentes
  self.model_class = 'ReservaRecurrente'

  def find_by_usuario(usuario_id)
    found_records = dataset.where(usuario_id:).all
    load_collection(found_records)
  end

  protected

  def load_object(a_hash)
    ReservaRecurrente.new(
      id: a_hash[:id],
      actividad_id: a_hash[:actividad_id],
      usuario_id: a_hash[:usuario_id],
      dia_semana: a_hash[:dia_semana],
      horario: a_hash[:horario],
      cancha_id: a_hash[:cancha_id],
      created_on: a_hash[:created_on],
      updated_on: a_hash[:updated_on]
    )
  end

  def changeset(reserva)
    {
      actividad_id: reserva.actividad_id,
      usuario_id: reserva.usuario_id,
      dia_semana: reserva.dia_semana,
      horario: reserva.horario,
      created_on: reserva.created_on,
      updated_on: reserva.updated_on,
      cancha_id: reserva.cancha_id
    }
  end
end
