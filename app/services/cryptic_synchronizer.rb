require "net/http"

class CrypticSynchronizer
  class FetchError < StandardError; end

  Result = Struct.new(:success?, :status, :error, :synchronization, keyword_init: true)

  FIELD_MAP = {
    "enunciado" => :statement,
    "enumeracion" => :enumeration,
    "respuesta" => :answer,
    "definiciones" => :definitions,
    "indicadores" => :indicators,
    "material" => :material,
    "tipo" => :cryptic_type,
    "dificultad" => :difficulty,
    "ayuda" => :hint,
    "explicacion" => :explanation,
    "autor" => :author
  }.freeze

  OPEN_TIMEOUT = 10
  READ_TIMEOUT = 10
  CATALOG_PATH = "/v1/cryptics.json"

  NETWORK_ERRORS = [
    Timeout::Error,
    SocketError,
    SystemCallError,
    EOFError,
    IOError,
    OpenSSL::SSL::SSLError,
    Net::ProtocolError,
    URI::InvalidURIError,
    FetchError
  ].freeze

  DEFAULT_FETCHER = lambda do |url|
    uri = URI.parse(url)
    raise FetchError, "invalid or non-HTTP URL: #{url}" unless uri.is_a?(URI::HTTP) && uri.host.present?

    http = Net::HTTP.new(uri.host, uri.port)
    http.use_ssl = uri.scheme == "https"
    http.open_timeout = OPEN_TIMEOUT
    http.read_timeout = READ_TIMEOUT
    http.max_retries = 0

    response = http.start { |client| client.get(uri.request_uri) }
    raise FetchError, "unexpected HTTP status #{response.code}" unless response.is_a?(Net::HTTPSuccess)

    response.body
  end

  def self.call(user:, fetcher: DEFAULT_FETCHER)
    new(user: user, fetcher: fetcher).call
  end

  def initialize(user:, fetcher:)
    @user = user
    @fetcher = fetcher
  end

  def call
    setting = Setting.first
    return failed_result(:missing_source_url) if setting&.source_url.blank?

    begin
      catalog = JSON.parse(fetcher.call(catalog_url(setting.source_url)))
    rescue JSON::ParserError
      return failed_result(:invalid_catalog)
    rescue *NETWORK_ERRORS
      return failed_result(:fetch_failed)
    end

    return failed_result(:invalid_catalog) unless valid_catalog?(catalog)

    synchronize(catalog)
  end

  private
    attr_reader :user, :fetcher

    def catalog_url(source_url)
      url = source_url.strip
      return url if URI.parse(url).path.to_s.end_with?(".json")

      "#{url.sub(%r{/+\z}, "")}#{CATALOG_PATH}"
    end

    def valid_catalog?(catalog)
      catalog.is_a?(Hash) && catalog["version"].present? &&
        catalog["cripticos"].is_a?(Array) && catalog["cripticos"].any? { |entry| identified?(entry) }
    end

    def identified?(entry)
      entry.is_a?(Hash) && entry["id"].present?
    end

    def synchronize(catalog)
      version = catalog["version"]
      entries = catalog["cripticos"]

      ActiveRecord::Base.transaction do
        last_version = Synchronization.order(created_at: :desc, id: :desc).pick(:version)
        next unchanged_result if last_version == version

        process(entries, version)
      end
    end

    def process(entries, version)
      created_ids = []
      updated_ids = []
      rejected = []
      present_source_ids = []
      seen_ids = []

      entries.each do |entry|
        source_id = entry.is_a?(Hash) ? entry["id"] : nil

        reasons = structural_rejection_reasons(entry)
        if reasons.present?
          rejected << rejection(source_id, reasons)
          next
        end

        if seen_ids.include?(source_id)
          rejected << rejection(source_id, [ I18n.t("cryptic_synchronizer.rejection_reasons.duplicate_id") ])
          next
        end

        seen_ids << source_id
        present_source_ids << source_id

        process_entry(entry, source_id, created_ids, updated_ids, rejected)
      end

      deactivated_ids = Cryptic.active.where.not(source_id: present_source_ids).pluck(:source_id)
      Cryptic.where(source_id: deactivated_ids).update_all(active: false, updated_at: Time.current)

      synchronized_result(record_synchronization(version, created_ids, updated_ids, deactivated_ids, rejected))
    end

    def process_entry(entry, source_id, created_ids, updated_ids, rejected)
      cryptic = Cryptic.find_or_initialize_by(source_id: source_id)
      was_new_record = cryptic.new_record?
      cryptic.assign_attributes(map_attributes(entry))

      unless cryptic.valid?
        rejected << rejection(source_id, cryptic.errors.full_messages)
        return
      end

      if was_new_record
        cryptic.save!
        created_ids << source_id
      elsif cryptic.changed?
        cryptic.save!
        updated_ids << source_id
      end
    end

    def rejection(id, reasons)
      { "id" => id, "reasons" => reasons }
    end

    def structural_rejection_reasons(entry)
      return [ I18n.t("cryptic_synchronizer.rejection_reasons.not_a_hash") ] unless entry.is_a?(Hash)
      return [ I18n.t("cryptic_synchronizer.rejection_reasons.missing_id") ] if entry["id"].blank?

      []
    end

    def map_attributes(entry)
      FIELD_MAP.each_with_object({ source_id: entry["id"] }) do |(source_key, attribute), attrs|
        attrs[attribute] = entry[source_key] if entry.key?(source_key)
      end
    end

    def record_synchronization(version, created_ids, updated_ids, deactivated_ids, rejected)
      Synchronization.create!(
        user: user,
        version: version,
        created_count: created_ids.size,
        updated_count: updated_ids.size,
        deactivated_count: deactivated_ids.size,
        rejected_count: rejected.size,
        report: {
          "created" => created_ids,
          "updated" => updated_ids,
          "deactivated" => deactivated_ids,
          "rejected" => rejected
        }
      )
    end

    def synchronized_result(synchronization)
      Result.new(success?: true, status: :synchronized, error: nil, synchronization: synchronization)
    end

    def unchanged_result
      Result.new(success?: true, status: :unchanged, error: nil, synchronization: nil)
    end

    def failed_result(error)
      Result.new(success?: false, status: :failed, error: error, synchronization: nil)
    end
end
