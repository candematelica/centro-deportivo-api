require_relative '../../casos_de_uso/buscar_horarios_recurrentes_disponibles'
require_relative '../../dominio/dia_semana'

describe BuscarHorariosRecurrentesDisponibles do # rubocop:disable RSpec/MultipleMemoizedHelpers
  let(:repositorio_canchas) { instance_double('RepositorioCanchas') }
  let(:repositorio_actividades) { instance_double('RepositorioActividades') }
  let(:repositorio_reservas_recurrentes) { instance_double('RepositorioReservasRecurrentes') }
  let(:repositorio_reservas) { instance_double('RepositorioReservas') }
  let(:caso_de_uso) do
    described_class.new(
      ProveedorFechaTest.new,
      repositorio_canchas,
      repositorio_actividades,
      repositorio_reservas_recurrentes,
      repositorio_reservas
    )
  end
  let(:actividad) { instance_double('Actividad', id: 1) }

  before(:each) do
    allow(repositorio_actividades).to receive(:find).with(1).and_return(actividad)
  end

  def crear_doubles_canchas(actividad, cantidad)
    canchas = []
    cantidad.times do |i|
      canchas << instance_double('Cancha', id: i + 1, id_actividad: actividad.id)
    end
    allow(repositorio_canchas).to receive(:find_by_actividad).with(actividad.id).and_return(canchas)
    canchas
  end

  it 'devuelve horarios disponibles sin reservas existentes' do
    canchas = crear_doubles_canchas(actividad, 2)
    allow(repositorio_reservas_recurrentes).to receive(:find_by_dia_semana_y_canchas)
      .with(DiaSemana::LUNES, canchas).and_return([])
    allow(repositorio_reservas).to receive(:find_by_dia_y_canchas).with(DiaSemana::LUNES, canchas).and_return([])

    horarios_disponibles = caso_de_uso.ejecutar(actividad.id, DiaSemana::LUNES)

    expect(horarios_disponibles).to match_array(['08:00', '09:00', '10:00', '11:00', '12:00', '13:00', '14:00', '15:00', '16:00', '17:00', '18:00', '19:00', '20:00', '21:00', '22:00'])
  end

  it 'devuelve horarios disponibles considerando reservas recurrentes existentes' do
    canchas = crear_doubles_canchas(actividad, 2)
    allow(repositorio_reservas_recurrentes).to receive(:find_by_dia_semana_y_canchas)
      .with(DiaSemana::LUNES, canchas).and_return([
                                                    instance_double('ReservaRecurrente', horario: '10:00', cancha_id: 1),
                                                    instance_double('ReservaRecurrente', horario: '10:00', cancha_id: 2),
                                                    instance_double('ReservaRecurrente', horario: '12:00', cancha_id: 1)
                                                  ])
    allow(repositorio_reservas).to receive(:find_by_dia_y_canchas).with(DiaSemana::LUNES, canchas).and_return([])

    horarios_disponibles = caso_de_uso.ejecutar(1, DiaSemana::LUNES)

    expect(horarios_disponibles).to match_array(['08:00', '09:00', '11:00', '12:00', '13:00', '14:00', '15:00', '16:00', '17:00', '18:00', '19:00', '20:00', '21:00', '22:00'])
  end

  it 'devuelve horarios disponibles considerando reservas existentes' do # rubocop:disable RSpec/ExampleLength
    canchas = crear_doubles_canchas(actividad, 2)
    allow(repositorio_reservas_recurrentes).to receive(:find_by_dia_semana_y_canchas).with(DiaSemana::LUNES, canchas).and_return([])
    allow(repositorio_reservas).to receive(:find_by_dia_y_canchas).with(DiaSemana::LUNES, canchas)
                                                                  .and_return([
                                                                                instance_double('Reserva', turno: instance_double('Turno', horario: '09:00'), cancha_id: 1,
                                                                                                           estado: Reserva::ESTADO_CONFIRMADA),
                                                                                instance_double('Reserva', turno: instance_double('Turno', horario: '09:00'), cancha_id: 2,
                                                                                                           estado: Reserva::ESTADO_CONFIRMADA),
                                                                                instance_double('Reserva', turno: instance_double('Turno', horario: '10:00'), cancha_id: 1,
                                                                                                           estado: Reserva::ESTADO_CONFIRMADA)
                                                                              ])

    horarios_disponibles = caso_de_uso.ejecutar(1, DiaSemana::LUNES)

    expect(horarios_disponibles).to match_array(['08:00', '10:00', '11:00', '12:00', '13:00', '14:00', '15:00', '16:00', '17:00', '18:00', '19:00', '20:00', '21:00', '22:00'])
  end
end
