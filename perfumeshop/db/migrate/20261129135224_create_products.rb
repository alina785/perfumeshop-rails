class CreateProducts < ActiveRecord::Migration[8.1]
  def change
    create_table :products do |t|
      t.references :brand, null: false, foreign_key: true
      t.string :name
      t.text :description
      t.string :gender
      t.string :kind
      t.string :family
      t.string :notes_top
      t.string :notes_heart
      t.string :notes_base
      t.string :image_url
      t.boolean :archived

      t.timestamps
    end
  end
end
