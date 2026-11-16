class ApplicationQuery
  def self.call(...)
    new(...).call
  end

  private
    def execute(sql, *binds)
      ApplicationRecord.connection.select_all(ApplicationRecord.sanitize_sql_array([ sql, *binds ])).to_a
    end
end
