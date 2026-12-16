class CreateBlogSchema < ActiveRecord::Migration[8.1]
  def change
    # Perfil público que assina os posts (ex.: Pingo). Separado do login (User).
    create_table :authors do |t|
      t.string :name, null: false
      t.string :slug, null: false, index: { unique: true }
      t.text :bio
      t.text :voice_guide # como o autor "fala"; usado pelo Claude via MCP
      t.timestamps
    end

    create_table :author_memberships do |t|
      t.references :author, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.timestamps
    end
    add_index :author_memberships, [ :author_id, :user_id ], unique: true

    # Árvore de destinos (país > estado > região > cidade > local) e ficha prática.
    create_table :places do |t|
      t.string :name, null: false
      t.string :slug, null: false
      t.string :kind, null: false, default: "spot"
      t.references :parent, foreign_key: { to_table: :places }
      t.string :category
      t.decimal :latitude, precision: 10, scale: 7
      t.decimal :longitude, precision: 10, scale: 7
      t.string :maps_url
      t.string :address
      t.integer :altitude_m
      t.text :access_notes
      t.string :vehicle
      t.text :hours_text
      t.string :admission, null: false, default: "unknown"
      t.string :payment_notes
      t.string :website
      t.string :instagram
      t.string :phone
      t.date :info_checked_on
      t.timestamps
    end
    add_index :places, [ :parent_id, :slug ], unique: true

    create_table :trips do |t|
      t.string :title, null: false
      t.string :slug, null: false, index: { unique: true }
      t.text :summary
      t.date :starts_on
      t.date :ends_on
      t.references :origin_place, foreign_key: { to_table: :places }
      t.string :transport_mode
      t.string :occasion
      t.string :party
      t.integer :party_size
      t.string :main_currency, null: false, default: "BRL"
      t.timestamps
    end

    create_table :itinerary_days do |t|
      t.references :trip, null: false, foreign_key: true
      t.integer :position, null: false
      t.date :date
      t.string :title
      t.references :overnight_place, foreign_key: { to_table: :places }
      t.timestamps
    end
    add_index :itinerary_days, [ :trip_id, :position ], unique: true

    create_table :stops do |t|
      t.references :itinerary_day, null: false, foreign_key: true
      t.integer :position, null: false
      t.string :kind, null: false, default: "visit"
      t.string :outcome, null: false, default: "done"
      t.references :place, foreign_key: true
      t.string :name, null: false
      t.time :time
      t.integer :distance_km
      t.text :notes
      t.timestamps
    end

    create_table :posts do |t|
      t.references :author, null: false, foreign_key: true
      t.references :created_by, null: false, foreign_key: { to_table: :users }
      t.references :trip, foreign_key: true
      t.string :kind, null: false, default: "story"
      t.string :title, null: false
      t.string :slug, null: false, index: { unique: true }
      t.text :excerpt
      t.string :status, null: false, default: "draft"
      t.datetime :published_at
      t.string :origin, null: false, default: "panel"
      t.timestamps
    end
    add_index :posts, [ :status, :published_at ]

    create_table :photos do |t|
      t.references :trip, foreign_key: true
      t.references :place, foreign_key: true
      t.string :caption
      t.string :alt_text
      t.string :credit
      t.date :taken_on
      t.timestamps
    end

    create_table :tips do |t|
      t.string :kind, null: false, default: "tip"
      t.text :body, null: false
      t.references :place, foreign_key: true
      t.references :post, foreign_key: true
      t.timestamps
    end

    # Preço observado: sempre na moeda original, com data e fonte.
    create_table :prices do |t|
      t.references :place, foreign_key: true
      t.references :trip, foreign_key: true # define a cotação usada
      t.references :stop, foreign_key: true # quando foi gasto na viagem
      t.string :label, null: false
      t.bigint :amount_cents, null: false
      t.string :currency, null: false
      t.string :unit, null: false, default: "per_person"
      t.boolean :approximate, null: false, default: false
      t.date :observed_on, null: false
      t.string :source, null: false, default: "paid"
      t.string :notes
      t.timestamps
    end

    # Cotação registrada à mão para a viagem. Notação de câmbio: 1 base = rate quote
    # (ex.: base USD, quote ARS, rate 1230 => 1 dólar = 1.230 pesos).
    create_table :exchange_rates do |t|
      t.references :trip, null: false, foreign_key: true
      t.date :rate_on, null: false
      t.string :base_currency, null: false
      t.string :quote_currency, null: false
      t.decimal :rate, precision: 18, scale: 6, null: false
      t.string :kind, null: false, default: "official"
      t.boolean :reference_only, null: false, default: false # só para mostrar; não converte preços
      t.string :notes
      t.timestamps
    end
    add_index :exchange_rates, [ :trip_id, :base_currency, :quote_currency, :rate_on ]

    create_table :tags do |t|
      t.string :name, null: false
      t.string :slug, null: false, index: { unique: true }
      t.timestamps
    end

    create_table :post_tags do |t|
      t.references :post, null: false, foreign_key: true
      t.references :tag, null: false, foreign_key: true
    end
    add_index :post_tags, [ :post_id, :tag_id ], unique: true

    # Métricas agregadas por dia, sem cookie e sem dado pessoal.
    create_table :post_stats do |t|
      t.references :post, null: false, foreign_key: true
      t.date :stat_on, null: false
      t.integer :views, null: false, default: 0
      t.integer :visitors, null: false, default: 0
      t.jsonb :referrers, null: false, default: {}
    end
    add_index :post_stats, [ :post_id, :stat_on ], unique: true

    create_table :useful_clicks do |t|
      t.references :post, null: false, foreign_key: true
      t.references :place, foreign_key: true
      t.date :click_on, null: false
      t.string :kind, null: false
      t.integer :clicks, null: false, default: 0
    end
    add_index :useful_clicks, [ :post_id, :place_id, :click_on, :kind ], unique: true, name: "index_useful_clicks_unique_day"
  end
end
