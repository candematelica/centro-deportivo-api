require_relative '../../casos_de_uso/buscar_horarios_recurrentes_disponibles'
require_relative '../../dominio/dia_semana'

describe BuscarHorariosRecurrentesDisponibles do
  let(:repositorio_actividades) { instance_double('RepositorioActividades') }
  let(:servicio_buscador_canchas_disponibles) { instance_double('ServicioBuscadorCanchasDisponibles') }
  let(:caso_de_uso) do
    described_class.new(
      repositorio_actividades,
      servicio_buscador_canchas_disponibles
    )
  end
  let(:actividad) { instance_double('Actividad', id: 1) }

  before(:each) do
    allow(repositorio_actividades).to receive(:find).with(1).and_return(actividad)
  end

  it 'devuelve horarios disponibles sin reservas existentes' do
    allow(servicio_buscador_canchas_disponibles).to receive(:obtener_canchas_recurrentes_disponibles)
      .and_return([instance_double('Cancha')])

    horarios_disponibles = caso_de_uso.ejecutar(actividad.id, DiaSemana::LUNES)

    expect(horarios_disponibles).to match_array(['08:00', '09:00', '10:00', '11:00', '12:00', '13:00', '14:00', '15:00', '16:00', '17:00', '18:00', '19:00', '20:00', '21:00', '22:00'])
  end

  it 'devuelve horarios disponibles considerando reservas existentes' do
    allow(servicio_buscador_canchas_disponibles).to receive(:obtener_canchas_recurrentes_disponibles)
      .with(actividad, anything)
      .and_return([instance_double('Cancha')])
    allow(servicio_buscador_canchas_disponibles).to receive(:obtener_canchas_recurrentes_disponibles)
      .with(actividad, TurnoRecurrente.new('09:00', DiaSemana::LUNES))
      .and_return([])

    horarios_disponibles = caso_de_uso.ejecutar(1, DiaSemana::LUNES)

    expect(horarios_disponibles).to match_array(['08:00', '10:00', '11:00', '12:00', '13:00', '14:00', '15:00', '16:00', '17:00', '18:00', '19:00', '20:00', '21:00', '22:00'])
  end
end
