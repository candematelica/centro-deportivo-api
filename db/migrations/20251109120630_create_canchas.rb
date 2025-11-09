Sequel.migration do
  up do
    create_table(:canchas) do
      primary_key :id
      Integer :id_actividad
      Date :created_on
      Date :updated_on
    end
  end

  down do
    drop_table(:canchas)
  end
end
