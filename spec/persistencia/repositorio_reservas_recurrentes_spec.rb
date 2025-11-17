require 'integration_helper'
require_relative '../../dominio/reserva_recurrente'
require_relative '../../persistencia/repositorio_reservas_recurrentes'

describe RepositorioReservasRecurrentes, integration: true do
  let(:repositorio_usuarios) { RepositorioUsuarios.new }
  let(:usuario) do
    usuario = instance_double('Usuario', id: 1)
    allow(usuario).to receive(:id).and_return(1)
    allow(repositorio_usuarios).to receive(:find).with(1).and_return(usuario)
    usuario
  end
  let(:repositorio_actividades) { RepositorioActividades.new }
  let(:actividad) do
    actividad = instance_double('Actividad', id: 1)
    allow(actividad).to receive(:id).and_return(1)
    allow(repositorio_actividades).to receive(:find).with(1).and_return(actividad)
    actividad
  end
  let(:repositorio) { described_class.new(repositorio_usuarios, repositorio_actividades) }

  it 'deberia guardar y asignar id si la reserva recurrente es nueva' do
    reserva_recurrente = ReservaRecurrente.new(
      usuario:,
      actividad:,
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
                         usuario:,
                         actividad:,
                         dia_semana: ReservaRecurrente::DIA_LUNES,
                         horario: '15:00',
                         cancha_id: 1
                       ))
      repositorio.save(ReservaRecurrente.new(
                         usuario:,
                         actividad:,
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

  describe 'find_by_dia_semana_y_canchas' do
    it 'deberia recuperar las reservas recurrentes por dia de semana y canchas' do # rubocop:disable RSpec/ExampleLength
      cancha1 = instance_double('Cancha', id: 1)
      cancha2 = instance_double('Cancha', id: 2)

      # A incluir
      repositorio.save(ReservaRecurrente.new(
                         usuario:,
                         actividad:,
                         dia_semana: ReservaRecurrente::DIA_LUNES,
                         horario: '15:00',
                         cancha_id: 1
                       ))
      repositorio.save(ReservaRecurrente.new(
                         usuario:,
                         actividad:,
                         dia_semana: ReservaRecurrente::DIA_LUNES,
                         horario: '16:00',
                         cancha_id: 2
                       ))

      repositorio.save(ReservaRecurrente.new(
                         usuario:,
                         actividad:,
                         dia_semana: ReservaRecurrente::DIA_MARTES,
                         horario: '17:00',
                         cancha_id: 1
                       ))
      repositorio.save(ReservaRecurrente.new(
                         usuario:,
                         actividad:,
                         dia_semana: ReservaRecurrente::DIA_LUNES,
                         horario: '18:00',
                         cancha_id: 3
                       ))

      reservas_encontradas = repositorio.find_by_dia_semana_y_canchas(ReservaRecurrente::DIA_LUNES, [cancha1, cancha2])

      expect(reservas_encontradas.size).to eq(2)
      expect(reservas_encontradas).to include(
        have_attributes(dia_semana: ReservaRecurrente::DIA_LUNES, horario: '15:00', cancha_id: 1),
        have_attributes(dia_semana: ReservaRecurrente::DIA_LUNES, horario: '16:00', cancha_id: 2)
      )
    end

    it 'deberia retornar un arreglo vacio si no hay reservas para el dia y canchas especificadas' do
      repositorio.save(ReservaRecurrente.new(
                         usuario:,
                         actividad:,
                         dia_semana: ReservaRecurrente::DIA_MARTES,
                         horario: '15:00',
                         cancha_id: 1
                       ))

      reservas_encontradas = repositorio.find_by_dia_semana_y_canchas(ReservaRecurrente::DIA_LUNES, [instance_double('Cancha', id: 1), instance_double('Cancha', id: 2)])

      expect(reservas_encontradas).to be_empty
    end
  end
end
