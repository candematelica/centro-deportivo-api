require 'integration_helper'
require_relative '../../dominio/reserva_recurrente'
require_relative '../../persistencia/repositorio_reservas_recurrentes'

describe RepositorioReservasRecurrentes, integration: true do
  let(:repositorio) { described_class.new }

  it 'deberia guardar y asignar id si la reserva recurrente es nueva' do
    reserva_recurrente = ReservaRecurrente.new(
      usuario_id: 1,
      actividad_id: 1,
      dia_semana: ReservaRecurrente::DIA_LUNES,
      horario: '18:00',
      cancha_id: 1
    )
    repositorio.save(reserva_recurrente)
    expect(reserva_recurrente.id).not_to be_nil
  end

  describe 'find_by_usuario' do
    it 'deberia recuperar las reservas recurrentes por usuario_id' do # rubocop:disable RSpec/ExampleLength
      repositorio.save(ReservaRecurrente.new(
                         usuario_id: 1,
                         actividad_id: 1,
                         dia_semana: ReservaRecurrente::DIA_LUNES,
                         horario: '15:00',
                         cancha_id: 1
                       ))
      repositorio.save(ReservaRecurrente.new(
                         usuario_id: 1,
                         actividad_id: 2,
                         dia_semana: ReservaRecurrente::DIA_MARTES,
                         horario: '16:00',
                         cancha_id: 2
                       ))

      reservas_encontradas = repositorio.find_by_usuario(1)

      expect(reservas_encontradas.size).to eq(2)
      expect(reservas_encontradas).to include(
        have_attributes(dia_semana: ReservaRecurrente::DIA_LUNES, horario: '15:00'),
        have_attributes(dia_semana: ReservaRecurrente::DIA_MARTES, horario: '16:00')
      )
    end
  end
end
