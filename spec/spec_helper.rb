require 'simplecov'
SimpleCov.start

require 'webmock/rspec'
require 'spec_constants'
require 'api_stubs'

RSpec.configure do |c|
  c.expect_with :rspec do |expectations|
    expectations.syntax = [:expect, :should]
  end
  c.before(:suite) do
    WebMock.disable_net_connect!
  end
  c.before(:each) do
    register_api_stubs
  end
end

RSpec::Matchers.define :have_JSON_error_code do |expected|
  match do |actual|
    actual['error']['code'] == expected.to_s
  end
end
