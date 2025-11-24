require_relative '../../servicios/servicio_buscador_canchas_disponibles'

# Al depender de varios repositorios, se utilizan múltiples memoized helpers
# para simplificar la creación de los doubles necesarios, evitando duplicados.
# Ya se cuenta con lo mínimo indispensable
describe ServicioBuscadorCanchasDisponibles do
  let(:repositorios) do
    {
      canchas: instance_double('RepositorioCanchas'),
      reservas: instance_double('RepositorioReservas'),
      reservas_recurrentes: instance_double('RepositorioReservasRecurrentes'),
      participantes: instance_double('RepositorioParticipantesReserva')
    }
  end
  let(:servicio_enviador_notificaciones) { instance_double('ServicioEnviadorNotificaciones') }
  let(:servicio) do
    described_class.new(
      repositorios[:canchas],
      repositorios[:reservas],
      repositorios[:reservas_recurrentes],
      repositorios[:participantes],
      servicio_enviador_notificaciones
    )
  end

  let(:actividad) { instance_double('Actividad', id: 1) }
  let(:canchas) { [instance_double('Cancha', id: 1), instance_double('Cancha', id: 2)] }

  def registrar_doubles(reservas, reservas_recurrentes, canchas_doubles = canchas) # rubocop:disable Metrics/AbcSize
    allow(repositorios[:canchas]).to receive(:find_by_actividad).with(actividad.id).and_return(canchas_doubles)
    allow(repositorios[:reservas]).to receive(:find_by_fecha_cancha_ids)
      .with(canchas_doubles.map(&:id), Date.new(2025, 11, 17)).and_return(reservas)
    allow(repositorios[:reservas]).to receive(:find_by_dia_y_canchas)
      .with(DiaSemana::LUNES, canchas_doubles).and_return(reservas)
    allow(repositorios[:reservas_recurrentes]).to receive(:find_by_dia_semana_y_canchas)
      .with(DiaSemana::LUNES, canchas_doubles).and_return(reservas_recurrentes)
  end

  def registrar_doubles_participantes_a_notificar(reserva, participantes) # rubocop:disable Metrics/AbcSize
    allow(repositorios[:participantes]).to receive(:find_by_reserva).with(reserva.id).and_return(participantes)
    allow(servicio_enviador_notificaciones).to receive(:enviar).with(instance_of(NotificacionReservaAbiertaCancelada))
    expect(servicio_enviador_notificaciones).to receive(:enviar).exactly(participantes.size).times
  end

  describe 'obtener_canchas_disponibles' do
    it 'devuelve todas las canchas si no hay reservas ni reservas recurrentes para un horario dado' do
      registrar_doubles(
        [], []
      )
      expect(servicio.obtener_canchas_disponibles(actividad, Turno.new('10:00', Date.new(2025, 11, 17)))).to match_array(canchas)
    end

    # Se prioriza un test más legible sobre uno más compacto en líneas
    # rubocop:disable RSpec/ExampleLength
    it 'devuelve canchas disponibles excluyendo ocupadas por reservas y reservas recurrentes', :aggregate_failures do
      registrar_doubles(
        [
          instance_double('Reserva', turno: instance_double('Turno', horario: '10:00'), cancha_id: 1, estado: Reserva::ESTADO_CONFIRMADA),
          instance_double('Reserva', turno: instance_double('Turno', horario: '11:00'), cancha_id: 1, estado: Reserva::ESTADO_CONFIRMADA)
        ],
        [
          instance_double('ReservaRecurrente', horario: '10:00', cancha_id: 2, estado: ReservaRecurrente::ESTADO_ACTIVA),
          instance_double('ReservaRecurrente', horario: '12:00', cancha_id: 2, estado: ReservaRecurrente::ESTADO_ACTIVA)
        ]
      )

      expect(servicio.obtener_canchas_disponibles(actividad, Turno.new('10:00', Date.new(2025, 11, 17)))).to be_empty
      expect(servicio.obtener_canchas_disponibles(actividad, Turno.new('11:00', Date.new(2025, 11, 17)))).to match_array([canchas[1]])
      expect(servicio.obtener_canchas_disponibles(actividad, Turno.new('12:00', Date.new(2025, 11, 17)))).to match_array([canchas[0]])
    end
    # rubocop:enable RSpec/ExampleLength

    it 'devuelve canchas vacías e incompletas' do
      registrar_doubles(
        [
          instance_double('Reserva', turno: instance_double('Turno', horario: '10:00'), cancha_id: 1, estado: Reserva::ESTADO_INCOMPLETA)
        ], []
      )

      expect(servicio.obtener_canchas_disponibles(actividad, Turno.new('10:00', Date.new(2025, 11, 17)))).to match_array(canchas)
    end
  end

  describe 'obtener_cancha_a_asignar' do
    it 'no asigna cancha si no hay canchas disponibles' do
      registrar_doubles([], [], [])

      expect do
        servicio.obtener_cancha_a_asignar(
          actividad,
          Turno.new('10:00', Date.new(2025, 11, 17)),
          ReservaAbierta::TIPO
        )
      end.to raise_error(HorarioNoDisponibleError)
    end

    it 'asigna una cancha vacía si hay disponibles' do
      registrar_doubles([], [])

      cancha_asignada = servicio.obtener_cancha_a_asignar(
        actividad,
        Turno.new('10:00', Date.new(2025, 11, 17)),
        ReservaAbierta::TIPO
      )

      expect(cancha_asignada).to eq(canchas[0])
    end

    it 'asigna una cancha incompleta si no hay vacías sin cancelar reservas abiertas' do
      registrar_doubles([instance_double('Reserva', turno: instance_double('Turno', horario: '10:00'), cancha_id: 1, estado: Reserva::ESTADO_CONFIRMADA),
                         instance_double('Reserva', turno: instance_double('Turno', horario: '10:00'), cancha_id: 2, estado: Reserva::ESTADO_INCOMPLETA)], [])

      expect(servicio.obtener_cancha_a_asignar(
               actividad,
               Turno.new('10:00', Date.new(2025, 11, 17)),
               ReservaAbierta::TIPO
             )).to eq(canchas[1])
    end

    it 'asigna una cancha incompleta y cancela reservas incompletas si no hay vacías para una reserva cerrada' do
      reserva_a_cancelar = instance_double('Reserva', id: 1, turno: instance_double('Turno', horario: '10:00'), cancha_id: 2, estado: Reserva::ESTADO_INCOMPLETA)
      registrar_doubles([instance_double('Reserva', turno: instance_double('Turno', horario: '10:00'), cancha_id: 1, estado: Reserva::ESTADO_CONFIRMADA), reserva_a_cancelar], [])
      allow(reserva_a_cancelar).to receive(:modificar_estado).with(Reserva::ESTADO_CANCELADA)
      allow(repositorios[:reservas]).to receive(:save).with(reserva_a_cancelar)
      registrar_doubles_participantes_a_notificar(reserva_a_cancelar, [instance_double('ParticipanteReserva', participante: instance_double('Usuario'), reserva: reserva_a_cancelar)])

      expect(servicio.obtener_cancha_a_asignar(
               actividad,
               Turno.new('10:00', Date.new(2025, 11, 17)),
               ReservaCerrada::TIPO
             )).to eq(canchas[1])
    end
  end

  describe 'obtener_canchas_recurrentes_disponibles' do
    it 'devuelve todas las canchas si no hay reservas ni reservas recurrentes para un horario dado' do
      registrar_doubles([], [])

      expect(servicio.obtener_canchas_recurrentes_disponibles(
               actividad,
               TurnoRecurrente.new('10:00', DiaSemana::LUNES)
             )).to match_array(canchas)
    end

    it 'devuelve canchas disponibles excluyendo ocupadas por reservas y reservas recurrentes', :aggregate_failures do
      registrar_doubles([instance_double('Reserva', turno: instance_double('Turno', horario: '10:00'), cancha_id: 1, estado: Reserva::ESTADO_CONFIRMADA),
                         instance_double('Reserva', turno: instance_double('Turno', horario: '11:00'), cancha_id: 1, estado: Reserva::ESTADO_CONFIRMADA)],
                        [instance_double('ReservaRecurrente', horario: '10:00', cancha_id: 2, estado: ReservaRecurrente::ESTADO_ACTIVA),
                         instance_double('ReservaRecurrente', horario: '12:00', cancha_id: 2, estado: ReservaRecurrente::ESTADO_ACTIVA)])

      expect(servicio.obtener_canchas_recurrentes_disponibles(actividad, TurnoRecurrente.new('10:00', DiaSemana::LUNES))).to be_empty
      expect(servicio.obtener_canchas_recurrentes_disponibles(actividad, TurnoRecurrente.new('11:00', DiaSemana::LUNES))).to match_array([canchas[1]])
      expect(servicio.obtener_canchas_recurrentes_disponibles(actividad, TurnoRecurrente.new('12:00', DiaSemana::LUNES))).to match_array([canchas[0]])
    end

    it 'devuelve canchas vacías e incompletas' do
      registrar_doubles(
        [instance_double('Reserva', turno: instance_double('Turno', horario: '10:00'), cancha_id: 1, estado: Reserva::ESTADO_INCOMPLETA)],
        []
      )

      expect(servicio.obtener_canchas_recurrentes_disponibles(
               actividad,
               TurnoRecurrente.new('10:00', DiaSemana::LUNES)
             )).to match_array(canchas)
    end
  end

  describe 'obtener_cancha_recurrente_a_asignar' do
    it 'no asigna cancha si no hay canchas disponibles' do
      registrar_doubles([], [], [])

      expect do
        servicio.obtener_cancha_recurrente_a_asignar(
          actividad,
          TurnoRecurrente.new('10:00', DiaSemana::LUNES)
        )
      end.to raise_error(HorarioNoDisponibleError)
    end

    it 'asigna una cancha vacía si hay disponibles' do
      registrar_doubles([], [])

      cancha_asignada = servicio.obtener_cancha_recurrente_a_asignar(
        actividad,
        TurnoRecurrente.new('10:00', DiaSemana::LUNES)
      )

      expect(cancha_asignada).to eq(canchas[0])
    end

    it 'asigna una cancha incompleta y cancela reservas incompletas si no hay vacías para una reserva cerrada' do
      reserva_a_cancelar = instance_double('Reserva', id: 1, turno: instance_double('Turno', horario: '10:00'), cancha_id: 2, estado: Reserva::ESTADO_INCOMPLETA)
      registrar_doubles([instance_double('Reserva', turno: instance_double('Turno', horario: '10:00'), cancha_id: 1, estado: Reserva::ESTADO_CONFIRMADA), reserva_a_cancelar], [])
      allow(reserva_a_cancelar).to receive(:modificar_estado).with(Reserva::ESTADO_CANCELADA)
      allow(repositorios[:reservas]).to receive(:save).with(reserva_a_cancelar)
      registrar_doubles_participantes_a_notificar(reserva_a_cancelar, [instance_double('ParticipanteReserva', participante: instance_double('Usuario'), reserva: reserva_a_cancelar)])

      expect(servicio.obtener_cancha_recurrente_a_asignar(
               actividad,
               TurnoRecurrente.new('10:00', DiaSemana::LUNES)
             )).to eq(canchas[1])
    end
  end
end
