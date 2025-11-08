Sequel.migration do
  up do
    alter_table(:usuarios) do
      add_column :nombre, String
      add_column :username, String
    end
  end

  down do
    alter_table(:usuarios) do
      drop_column :nombre
      drop_column :username
    end
  end
end
