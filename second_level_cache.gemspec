# frozen_string_literal: true

require_relative "lib/second_level_cache/version"

Gem::Specification.new do |spec|
  spec.name = "second_level_cache"
  spec.version = SecondLevelCache::VERSION
  spec.authors = ["Hooopo"]
  spec.summary = "Write-through and read-through caching of Active Record models by id."
  spec.homepage = "https://github.com/ansdelft/second_level_cache"
  spec.license = "MIT"
  spec.required_ruby_version = ">= 4.0"
  spec.metadata["rubygems_mfa_required"] = "true"

  spec.files = Dir["lib/**/*.rb", "README.md", "LICENSE", "CHANGELOG.md"]
  spec.require_paths = ["lib"]

  spec.add_dependency("activerecord", ">= 8.1")
  spec.add_dependency("activesupport", ">= 8.1")
  spec.add_dependency("zeitwerk", ">= 2.6")
end
