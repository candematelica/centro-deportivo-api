Sequel.migration do
  up do
    create_table(:reservas_recurrentes) do
      primary_key :id
      Integer :actividad_id
      Integer :usuario_id
      Integer :cancha_id
      String :dia_semana
      String :horario
      Date :created_on
      Date :updated_on
    end
  end

  down do
    drop_table(:reservas_recurrentes)
  end
end
