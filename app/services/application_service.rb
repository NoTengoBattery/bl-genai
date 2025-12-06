# frozen_string_literal: true

# Base class for all service objects
# Provides a common interface for service execution
class ApplicationService
  def self.call(...)
    new(...).call
  end

  def call
    raise NotImplementedError, "#{self.class}#call must be implemented"
  end
end
