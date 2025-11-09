Sequel.migration do
  up do
    create_table(:reservas) do
      primary_key :id
      Integer :actividad_id
      Date :fecha
      String :horario
      Integer :usuario_id
      Integer :cancha_id
      Date :created_on
      Date :updated_on
    end
  end

  down do
    drop_table(:reservas)
  end
end
