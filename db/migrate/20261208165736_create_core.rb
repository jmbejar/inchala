class CreateCore < ActiveRecord::Migration[8.1]
  def change
    create_table :settings do |t|
      t.integer :hens_count, null: false, default: 0
      t.integer :grams_per_hen, null: false, default: 110
      t.decimal :price_per_kg, precision: 10, scale: 2, null: false, default: 0
      t.integer :eggs_per_tray, null: false, default: 30
      t.timestamps
    end

    create_table :daily_logs do |t|
      t.date :date, null: false, index: { unique: true }
      t.integer :hens_count, null: false
      t.integer :grams_per_hen, null: false
      t.decimal :feed_kg_override, precision: 8, scale: 3
      t.decimal :price_per_kg, precision: 10, scale: 2, null: false
      t.boolean :water_ok, null: false, default: false
      t.integer :eggs_morning
      t.integer :eggs_afternoon
      t.text :notes
      t.datetime :closed_at
      t.timestamps
    end

    create_table :items do |t|
      t.string :name, null: false
      t.string :kind, null: false
      t.integer :frequency_days
      t.integer :position, null: false, default: 0
      t.boolean :active, null: false, default: true
      t.timestamps
    end
    add_index :items, [ :kind, :position ]

    create_table :ticks do |t|
      t.references :daily_log, null: false, foreign_key: true
      t.references :item, null: false, foreign_key: true
      t.timestamps
    end
    add_index :ticks, [ :daily_log_id, :item_id ], unique: true
  end
end
