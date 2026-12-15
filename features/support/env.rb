require 'simplecov'
SimpleCov.start

require 'webmock'
require File.expand_path('../../../spec/spec_constants.rb', __FILE__)
require File.expand_path('../../../spec/api_stubs.rb', __FILE__)

ENV['HETZNER_API_CUCUMBER_TEST'] = "1"

Before do
  @aruba_timeout_seconds = 60
  WebMock.enable!
  WebMock.reset!
  WebMock.disable_net_connect!
  register_api_stubs
end

require 'aruba/cucumber'
