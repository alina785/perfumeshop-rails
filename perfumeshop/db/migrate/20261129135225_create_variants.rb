class CreateVariants < ActiveRecord::Migration[8.1]
  def change
    create_table :variants do |t|
      t.references :product, null: false, foreign_key: true
      t.integer :volume
      t.decimal :price, precision: 10, scale: 2
      t.integer :stock

      t.timestamps
    end
  end
end
