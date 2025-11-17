require_relative './abstract_repository'
require_relative '../dominio/turno'

class RepositorioReservas < AbstractRepository
  self.table_name = :reservas
  self.model_class = 'Reserva'

  def find_by_fecha_horario_cancha_ids(cancha_ids, fecha, horario)
    found_records = dataset.where(cancha_id: cancha_ids, fecha:, horario:).all
    load_collection(found_records)
  end

  def find_by_fecha_cancha_ids(cancha_ids, fecha)
    found_records = dataset.where(cancha_id: cancha_ids, fecha:).all
    load_collection(found_records)
  end

  def find_by_usuario(usuario_id)
    found_records = dataset.where(usuario_id:).all
    load_collection(found_records)
  end

  def find_by_actividad_id(actividad_id)
    found_records = dataset.where(actividad_id:).all
    load_collection(found_records)
  end

  protected

  def load_object(a_hash)
    Reserva.new(a_hash[:actividad_id], Turno.new(a_hash[:horario], a_hash[:fecha]), a_hash[:usuario_id], a_hash[:cancha_id], a_hash[:tipo_reserva], a_hash[:id], a_hash[:estado],
                a_hash[:estado_actualizado_en])
  end

  def changeset(reserva)
    {
      actividad_id: reserva.actividad_id,
      fecha: reserva.turno.fecha,
      horario: reserva.turno.horario,
      usuario_id: reserva.usuario_id,
      cancha_id: reserva.cancha_id,
      estado: reserva.estado,
      estado_actualizado_en: reserva.estado_actualizado_en,
      tipo_reserva: reserva.tipo
    }
  end
end
