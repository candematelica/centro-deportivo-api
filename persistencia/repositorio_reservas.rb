require_relative './abstract_repository'

class RepositorioReservas < AbstractRepository
  self.table_name = :reservas
  self.model_class = 'Reserva'

  protected

  def load_object(a_hash)
    Reserva.new(a_hash[:actividad_id], a_hash[:fecha], a_hash[:horario], a_hash[:usuario_id], a_hash[:cancha_id], a_hash[:id])
  end

  def changeset(reserva)
    {
      actividad_id: reserva.actividad_id,
      fecha: reserva.fecha,
      horario: reserva.horario,
      usuario_id: reserva.usuario_id,
      cancha_id: reserva.cancha_id
    }
  end
end
