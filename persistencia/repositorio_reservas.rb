require_relative './abstract_repository'
require_relative '../dominio/turno'
require_relative '../dominio/reserva_factory'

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

  def find_by_confirmadas_en_dia_y_canchas(dia_semana, canchas)
    cancha_ids = canchas.map(&:id)
    found_records = dataset
                    .where(cancha_id: cancha_ids, estado: Reserva::ESTADO_CONFIRMADA)
                    .where(Sequel.lit('EXTRACT(DOW FROM fecha) = ?', dia_semana_a_pg_int(dia_semana)))
                    .all
    load_collection(found_records)
  end

  protected

  def load_object(row)
    turno = Turno.new(row[:horario], row[:fecha])
    ReservaFactory.crear(
      row[:tipo_reserva],
      row[:actividad_id],
      turno,
      row[:usuario_id],
      row[:cancha_id],
      row[:id],
      row[:estado],
      row[:estado_actualizado_en]
    )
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

  private

  DIAS_SEMANA_A_PG = {
    'domingo' => 0,
    'lunes' => 1,
    'martes' => 2,
    'miercoles' => 3,
    'jueves' => 4,
    'viernes' => 5,
    'sabado' => 6
  }.freeze

  def dia_semana_a_pg_int(dia_semana)
    DIAS_SEMANA_A_PG.fetch(dia_semana) do
      raise ArgumentError, "Día de semana inválido: #{dia_semana}"
    end
  end
end
