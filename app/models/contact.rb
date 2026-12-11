class Contact < ApplicationRecord
  # Quita espacios y pasa a minúsculas antes de validar y guardar,
  # para que "Ana@Mail.com " y "ana@mail.com" cuenten como el mismo email.
  normalizes :email, with: ->(email) { email.strip.downcase }

  validates :name, presence: true, length: { minimum: 2, maximum: 100, allow_blank: true }
  validates :email, presence: true,
                    uniqueness: true,
                    format: { with: URI::MailTo::EMAIL_REGEXP, allow_blank: true }
  # El teléfono es opcional; si se escribe, solo dígitos, +, - y espacios.
  validates :phone, format: { with: /\A[0-9+\-\s]{7,15}\z/ }, allow_blank: true

  scope :ordenados, -> { order(:name) }
  # Si no hay texto devuelve todos (el scope devuelve `all` cuando el bloque da nil).
  scope :buscar, ->(texto) {
    where("name ILIKE :q OR email ILIKE :q", q: "%#{sanitize_sql_like(texto)}%") if texto.present?
  }
end
