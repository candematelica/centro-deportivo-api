require_relative '../../casos_de_uso/crear_reserva'
require_relative '../../proveedor/proveedor_pronostico_clima_test'

describe CrearReserva do # rubocop:disable RSpec/MultipleMemoizedHelpers
  let(:proveedor_fecha) { ProveedorFechaTest.new }
  let(:proveedor_clima) { ProveedorPronosticoClimaTest.new }
  let(:repositorio_usuarios) { instance_double('RepositorioUsuarios') }
  let(:repositorio_actividades) { instance_double('RepositorioActividades') }
  let(:servicio_buscador_canchas_disponibles) { instance_double('ServicioBuscadorCanchasDisponibles') }
  let(:repositorio_reservas) { instance_double('RepositorioReservas') }
  let(:repositorio_participantes_reserva) { instance_double('RepositorioParticipantesReserva') }
  let(:casos_de_uso) do
    described_class.new(
      proveedor_fecha,
      repositorio_reservas,
      repositorio_usuarios,
      repositorio_actividades,
      repositorio_participantes_reserva,
      proveedor_clima,
      servicio_buscador_canchas_disponibles
    )
  end

  describe 'ejecutar' do # rubocop:disable RSpec/MultipleMemoizedHelpers
    it 'lanza error si usuario tiene baja reputacion' do
      usuario = instance_double('Usuario')
      actividad = Actividad.new('Padel', 4, 1500.0, 1)
      allow(usuario).to receive(:reputacion).and_return(1)
      allow(usuario).to receive(:penalizado?).and_return(true)
      allow(usuario).to receive(:resetear_penalizacion_si_expiro).with(anything)
      allow(repositorio_actividades).to receive(:find).with(1).and_return(actividad)
      allow(repositorio_usuarios).to receive(:find).with(1).and_return(usuario)
      expect { casos_de_uso.ejecutar(1, 1, Date.new(2025, 1, 9), '10:00', Reserva::RESERVA_CERRADA) }.to raise_error(UsuarioPenalizadoError)
    end

    it 'realiza una reserva cerrada correctamente' do # rubocop:disable RSpec/ExampleLength
      actividad = Actividad.new('Tenis', 2, 1000.0, 1)
      allow(repositorio_actividades).to receive(:find).with(1).and_return(actividad)

      allow(servicio_buscador_canchas_disponibles).to receive(:obtener_cancha_a_asignar).with(
        actividad, Turno.new('10:00', Date.new(2025, 1, 9)), Reserva::RESERVA_CERRADA
      ).and_return(Cancha.new(1, 1))

      allow(repositorio_usuarios).to receive(:find).with(1).and_return(Usuario.new('juan@gmail.com', 'Juan', 'juan123', 1))
      allow(repositorio_usuarios).to receive(:save).with(anything)
      allow(repositorio_reservas).to receive(:find).with(1)
      allow(repositorio_reservas).to receive(:save)
      allow(repositorio_participantes_reserva).to receive(:save)
      reserva = casos_de_uso.ejecutar(1, 1, Date.new(2025, 1, 9), '10:00', Reserva::RESERVA_CERRADA)
      expect(reserva).to have_attributes(actividad_id: 1, fecha: Date.new(2025, 1, 9), horario: '10:00', usuario_id: 1, tipo: Reserva::RESERVA_CERRADA)
    end

    it 'devuelve un error si la actividad no existe' do
      id_actividad = 999
      fecha = Date.new(2025, 1, 9)
      horario = '10:00'
      usuario = instance_double('Usuario')
      allow(repositorio_actividades).to receive(:find).with(id_actividad).and_raise(ObjectNotFound.new(Actividad, id_actividad))
      allow(repositorio_usuarios).to receive(:find).with(1).and_return(usuario)
      allow(usuario).to receive(:resetear_penalizacion_si_expiro).with(anything)
      allow(usuario).to receive(:penalizado?).and_return(false)
      allow(repositorio_usuarios).to receive(:save).with(anything)
      expect { casos_de_uso.ejecutar(1, id_actividad, fecha, horario, Reserva::RESERVA_CERRADA) }.to raise_error(ActividadNoEncontradaError)
    end

    it 'devuelve un error si el horario no está disponible' do
      allow(servicio_buscador_canchas_disponibles).to receive(:obtener_cancha_a_asignar).with(
        anything, Turno.new('10:00', Date.new(2025, 1, 9)), Reserva::RESERVA_CERRADA
      ).and_raise(HorarioNoDisponibleError)
      allow(repositorio_usuarios).to receive(:find).with(1).and_return(Usuario.new('juan@gmail.com', 'Juan', 'juan123', 1))
      allow(repositorio_usuarios).to receive(:find).with(2).and_return(Usuario.new('juan@gmail.com', 'Juan', 'juan123', 2))
      allow(repositorio_usuarios).to receive(:save).with(anything)
      allow(repositorio_actividades).to receive(:find).with(1).and_return(Actividad.new('Tenis', 2, 1000.0, 1))
      expect { casos_de_uso.ejecutar(1, 1, Date.new(2025, 1, 9), '10:00', Reserva::RESERVA_CERRADA) }.to raise_error(HorarioNoDisponibleError)
    end

    it 'devuelve un error si el horario no es válido' do
      allow(repositorio_usuarios).to receive(:find).with(1).and_return(Usuario.new('agustin', 'Agustin', 'agustin123', 1))
      allow(repositorio_actividades).to receive(:find).with(1).and_return(Actividad.new('Tenis', 2, 1000.0, 1))
      expect { casos_de_uso.ejecutar(1, 1, Date.new(2025, 1, 9), '07:00', Reserva::RESERVA_CERRADA) }.to raise_error(HorarioNoDisponibleError)
      expect { casos_de_uso.ejecutar(1, 1, Date.new(2025, 1, 9), '10:30', Reserva::RESERVA_CERRADA) }.to raise_error(HorarioNoDisponibleError)
      expect { casos_de_uso.ejecutar(1, 1, Date.new(2025, 1, 9), '23:00', Reserva::RESERVA_CERRADA) }.to raise_error(HorarioNoDisponibleError)
    end

    it 'realiza una reserva abierta correctamente' do # rubocop:disable RSpec/ExampleLength
      actividad = Actividad.new('Tenis', 2, 1000.0, 1)
      allow(servicio_buscador_canchas_disponibles).to receive(:obtener_cancha_a_asignar).with(
        actividad, Turno.new('10:00', Date.new(2025, 1, 9)), Reserva::RESERVA_ABIERTA
      ).and_return(Cancha.new(1, 1))
      usuario = Usuario.new('juan@gmail.com', 'Juan', 'juan123', 1)
      allow(repositorio_usuarios).to receive(:find).with(1).and_return(usuario)
      allow(repositorio_usuarios).to receive(:save).with(usuario)
      allow(repositorio_actividades).to receive(:find).with(1).and_return(actividad)
      allow(repositorio_reservas).to receive(:save)
      allow(repositorio_participantes_reserva).to receive(:save)

      reserva = casos_de_uso.ejecutar(1, 1, Date.new(2025, 1, 9), '10:00', Reserva::RESERVA_ABIERTA)
      expect(reserva).to have_attributes(actividad_id: 1, fecha: Date.new(2025, 1, 9), horario: '10:00', usuario_id: 1, tipo: Reserva::RESERVA_ABIERTA)
    end

    it 'no se reserva por condición climática adversa' do
      usuario = Usuario.new('juan@gmail.com', 'Juan', 'juan123', 1)
      allow(repositorio_usuarios).to receive(:find).with(1).and_return(usuario)
      allow(repositorio_usuarios).to receive(:save).with(anything)
      allow(repositorio_actividades).to receive(:find).with(1).and_return(Actividad.new('Tenis', 2, 1000.0, 1))
      proveedor_clima.pronostico = PronosticoClimaNoApto.new
      expect { casos_de_uso.ejecutar(1, 1, Date.new(2025, 1, 9), '10:00', Reserva::RESERVA_CERRADA) }.to raise_error(CondicionClimaticaNoAptaParaReservaError)
    end
  end
end
