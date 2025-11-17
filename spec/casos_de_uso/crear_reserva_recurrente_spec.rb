require_relative '../../casos_de_uso/crear_reserva_recurrente'

describe CrearReservaRecurrente do
  let(:proveedor_fecha) { ProveedorFechaTest.new }
  let(:reservas_recurrentes_repo) { instance_double('RepositorioReservasRecurrentes') }
  let(:actividades_repo) { instance_double('RepositorioActividades') }
  let(:caso_de_uso) { described_class.new(proveedor_fecha, reservas_recurrentes_repo, actividades_repo) }

  it 'crea una reserva recurrente exitosamente' do
    allow(actividades_repo).to receive(:find).with(1).and_return(instance_double('Actividad', id: 1))
    allow(reservas_recurrentes_repo).to receive(:save) { |reserva_recurrente| reserva_recurrente.id = 1 }

    reserva_recurrente = caso_de_uso.ejecutar(1, 1, 'lunes', '19:00')
    expect(reserva_recurrente).to have_attributes(
      id: 1, usuario_id: 1, actividad_id: 1,
      dia_semana: 'lunes', horario: '19:00',
      cancha_id: 1
    )
  end
end
