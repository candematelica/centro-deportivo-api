require_relative './abstract_repository'
require_relative '../dominio/turno'
require_relative '../dominio/reserva_factory'

class RepositorioReservas < AbstractRepository
  self.table_name = :reservas
  self.model_class = 'Reserva'

  def initialize(repositorio_actividades)
    super()
    @repositorio_actividades = repositorio_actividades
  end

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

  def find_by_dia_y_canchas(dia_semana, canchas)
    found_records = dataset
                    .where(cancha_id: canchas.map(&:id))
                    .where(Sequel.lit('EXTRACT(DOW FROM fecha) = ?', dia_semana_a_pg_int(dia_semana)))
                    .all
    load_collection(found_records)
  end

  protected

  # Puesto que Reserva es un objeto con muchos atributos no necesarios en el initialize,
  # se cargan manualmente los atributos adicionales luego de la creación del objeto.
  #
  # Se hace en este mismo lugar para mejorar el entendimiento evitando métodos adicionales.
  # rubocop:disable Metrics/AbcSize
  def load_object(row)
    actividad = @repositorio_actividades.find(row[:actividad_id])

    turno = Turno.new(row[:horario], row[:fecha])
    reserva = ReservaFactory.crear(
      row[:tipo_reserva],
      actividad,
      turno,
      row[:usuario_id],
      row[:cancha_id]
    )

    # Completar atributos adicionales que no son necesarios en initialize
    reserva.id = row[:id]
    reserva.created_on = row[:created_on]
    reserva.updated_on = row[:updated_on]
    reserva.estado = row[:estado]
    reserva.estado_actualizado_en = row[:estado_actualizado_en]

    reserva
  end
  # rubocop:enable Metrics/AbcSize

  def changeset(reserva)
    {
      actividad_id: reserva.actividad.id,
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
