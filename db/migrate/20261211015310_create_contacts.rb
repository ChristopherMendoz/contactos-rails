class CreateContacts < ActiveRecord::Migration[8.1]
  def change
    create_table :contacts do |t|
      t.string :name, null: false
      t.string :email, null: false
      t.string :phone
      t.text :notes

      t.timestamps
    end

    # El índice único garantiza en la base de datos lo que valida el modelo.
    add_index :contacts, :email, unique: true
  end
end
