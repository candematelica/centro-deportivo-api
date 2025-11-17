require_relative '../../casos_de_uso/buscar_horarios_recurrentes_disponibles'
require_relative '../../dominio/dia_semana'

describe BuscarHorariosRecurrentesDisponibles do
  let(:proveedor_fecha) { ProveedorFechaTest.new }
  let(:repositorio_canchas) { instance_double('RepositorioCanchas') }
  let(:repositorio_actividades) { instance_double('RepositorioActividades') }
  let(:repositorio_reservas_recurrentes) { instance_double('RepositorioReservasRecurrentes') }
  let(:caso_de_uso) do
    described_class.new(
      proveedor_fecha,
      repositorio_canchas,
      repositorio_actividades,
      repositorio_reservas_recurrentes
    )
  end

  it 'devuelve los horarios disponibles correctamente sin reservas' do
    canchas = [instance_double('Cancha', id: 1), instance_double('Cancha', id: 2)]
    allow(repositorio_canchas).to receive(:find_by_actividad).with(1).and_return(canchas)
    allow(repositorio_reservas_recurrentes).to receive(:find_by_dia_semana_y_canchas)
      .with(DiaSemana::LUNES, canchas).and_return([])

    horarios_disponibles = caso_de_uso.ejecutar(1, DiaSemana::LUNES)

    expect(horarios_disponibles).to match_array(['08:00', '09:00', '10:00', '11:00', '12:00', '13:00', '14:00', '15:00', '16:00', '17:00', '18:00', '19:00', '20:00', '21:00', '22:00'])
  end

  it 'devuelve los horarios disponibles correctamente con algunas reservas' do
    canchas = [instance_double('Cancha', id: 1), instance_double('Cancha', id: 2)]
    allow(repositorio_canchas).to receive(:find_by_actividad).with(1).and_return(canchas)
    allow(repositorio_reservas_recurrentes).to receive(:find_by_dia_semana_y_canchas)
      .with(DiaSemana::LUNES, canchas).and_return([
                                                    instance_double('ReservaRecurrente', horario: '10:00'),
                                                    instance_double('ReservaRecurrente', horario: '10:00'),
                                                    instance_double('ReservaRecurrente', horario: '12:00')
                                                  ])

    horarios_disponibles = caso_de_uso.ejecutar(1, DiaSemana::LUNES)

    expect(horarios_disponibles).to match_array(['08:00', '09:00', '11:00', '12:00', '13:00', '14:00', '15:00', '16:00', '17:00', '18:00', '19:00', '20:00', '21:00', '22:00'])
  end
end
