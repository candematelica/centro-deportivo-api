require_relative './abstract_repository'

class RepositorioReservasRecurrentes < AbstractRepository
  self.table_name = :reservas_recurrentes
  self.model_class = 'ReservaRecurrente'

  def initialize(repositorio_usuarios, repositorio_actividades)
    super()
    @repositorio_usuarios = repositorio_usuarios
    @repositorio_actividades = repositorio_actividades
  end

  def find_by_usuario(usuario_id)
    found_records = dataset.where(usuario_id:).all
    load_collection(found_records)
  end

  def find_by_dia_semana_y_canchas(dia_semana, canchas)
    found_records = dataset.where(dia_semana:, cancha_id: canchas.map(&:id)).all
    load_collection(found_records)
  end

  protected

  def load_object(a_hash)
    reserva_recurrente = ReservaRecurrente.new(
      actividad: @repositorio_actividades.find(a_hash[:actividad_id]),
      usuario: @repositorio_usuarios.find(a_hash[:usuario_id]),
      dia_semana: a_hash[:dia_semana],
      horario: a_hash[:horario],
      cancha_id: a_hash[:cancha_id],
      estado: a_hash[:estado],
      estado_actualizado_en: a_hash[:estado_actualizado_en]
    )

    reserva_recurrente.id = a_hash[:id]
    reserva_recurrente.created_on = a_hash[:created_on]
    reserva_recurrente.updated_on = a_hash[:updated_on]

    reserva_recurrente
  end

  def changeset(reserva)
    {
      actividad_id: reserva.actividad.id,
      usuario_id: reserva.usuario.id,
      dia_semana: reserva.dia_semana,
      horario: reserva.horario,
      created_on: reserva.created_on,
      updated_on: reserva.updated_on,
      cancha_id: reserva.cancha_id,
      estado: reserva.estado,
      estado_actualizado_en: reserva.estado_actualizado_en
    }
  end
end
