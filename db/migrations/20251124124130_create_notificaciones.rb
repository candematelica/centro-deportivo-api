Sequel.migration do
  up do
    create_table(:notificaciones) do
      primary_key :id
      String :tipo
      String :estado
      Integer :reserva_id
      Integer :usuario_id
      Date :created_on
      Date :updated_on
    end
  end

  down do
    drop_table(:notificaciones)
  end
end
