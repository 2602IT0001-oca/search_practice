module Searchable
  extend ActiveSupport::Concern

  class_methods do
    def ransackable_associations(_auth_object = nil)
      []
    end

    def search_results(query)
      # SQLite treats % and _ as wildcards in Ransack's LIKE expressions.
      # Narrow those searches to results containing the literal characters.
      ransackable_attributes.reduce(query.result.order(:id)) do |scope, field|
        term = query.public_send("#{field}_cont")
        next scope unless term&.match?(/[%_]/)

        escaped = sanitize_sql_like(term, "!")
        scope.where(arel_table[field].matches("%#{escaped}%", "!"))
      end
    end
  end
end
