module LikeSearchable
  extend ActiveSupport::Concern

  class_methods do
    def where_like(column, term)
      return all if term.blank?

      where(arel_table[column].matches("%#{sanitize_sql_like(term.to_s.downcase)}%", "\\", true))
    end
  end
end
