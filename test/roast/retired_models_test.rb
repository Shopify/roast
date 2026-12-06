# frozen_string_literal: true

require "test_helper"

module Roast
  class RetiredModelsTest < ActiveSupport::TestCase
    # OpenAI shuts down `gpt-5` on 2026-12-11; workflows and examples that pin it would start failing.
    RETIRED_MODELS = ["gpt-5"].freeze

    test "bundled workflows and examples do not pin retired models" do
      root = File.expand_path("../..", __dir__)
      files = Dir.glob(File.join(root, "{examples,internal,tutorial}", "**", "*.rb"))
      refute_empty files

      offenders = files.flat_map do |file|
        File.readlines(file).each_with_index.filter_map do |line, index|
          next unless line.match?(/\bmodel\b.*["'](#{RETIRED_MODELS.join("|")})["']/)

          "#{file.delete_prefix("#{root}/")}:#{index + 1}"
        end
      end

      assert_empty offenders, "retired model pinned in: #{offenders.join(", ")}"
    end
  end
end
