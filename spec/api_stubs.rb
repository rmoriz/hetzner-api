require 'webmock'

def fixture_path(resource, path)
  File.expand_path("fixtures/#{resource}/#{path}", __dir__)
end

def parse_fixture(resource, path)
  raw = File.binread(fixture_path(resource, path))
  head, body = raw.split(/\r?\n\r?\n/, 2)
  lines = head.to_s.lines.map(&:chomp)
  status = lines.shift.to_s.split(' ')[1].to_i
  headers = {}
  lines.each do |line|
    key, value = line.split(':', 2)
    headers[key.strip] = value.strip if value && !key.strip.empty?
  end
  { status: status, body: body.to_s, headers: headers }
end

def stub_api(method, resource, path, fixture, query = nil, fixture_resource = resource)
  url = "https://#{API_SERVER}/#{resource}"
  url << "/#{path}" if path
  stub = WebMock.stub_request(method, url)
  stub = stub.with(query: query) if query
  stub.to_return(parse_fixture(fixture_resource, fixture))
end

def register_api_stubs
stub_api :get, 'reset', nil, 'get.raw'
stub_api :get, 'reset', WORKING_IP, 'get_with_ip.raw'
stub_api :get, 'reset', UNKOWN_IP, 'get_with_ip_unknown.raw'
stub_api :get, 'reset', RESET_IP_NOT_AVAILABLE, 'get_with_ip_unavailable.raw'
stub_api :post, 'reset', WORKING_IP, 'post_with_ip.raw', type: 'sw'
stub_api :post, 'reset', WORKING_IP, 'post_with_ip_invalid_input.raw', type: 'foo'
stub_api :post, 'reset', RESET_IP_MANUAL_ACTIVE, 'post_with_ip_manual_active.raw', type: 'sw'
stub_api :post, 'reset', RESET_IP_NOT_AVAILABLE, 'post_with_ip_unavailable.raw', type: 'sw'
stub_api :post, 'reset', UNKOWN_IP, 'post_with_ip_unknown.raw', type: 'sw'

stub_api :get, 'boot', WORKING_IP, 'get_with_ip.raw'
stub_api :post, 'boot', "#{WORKING_IP}/rescue", 'rescue/post.raw', arch: '64', os: 'linux'
stub_api :delete, 'boot', "#{WORKING_IP}/rescue", 'rescue/delete.raw'
stub_api :get, 'boot', "#{WORKING_IP}/vnc", 'vnc/get.raw'
stub_api :post, 'boot', "#{WORKING_IP}/vnc", 'vnc/post.raw',
         arch: '32', lang: 'en_US', dist: 'Fedora-13'
stub_api :delete, 'boot', "#{WORKING_IP}/vnc", 'vnc/delete.raw'
stub_api :get, 'boot', "#{WORKING_IP}/plesk", 'plesk/get.raw'
stub_api :post, 'boot', "#{WORKING_IP}/plesk", 'plesk/post.raw',
         arch: '32', lang: 'en_US', dist: 'Fedora-13',
         hostname: 'dr-gerner-aus-gzsz.confixx.de'
stub_api :delete, 'boot', "#{WORKING_IP}/plesk", 'plesk/delete.raw'
stub_api :get, 'boot', "#{WORKING_IP}/linux", 'linux/get.raw'
stub_api :post, 'boot', "#{WORKING_IP}/linux", 'linux/post.raw',
         dist: 'CentOS 6.3 minimal', lang: 'en', arch: '64'
stub_api :delete, 'boot', "#{WORKING_IP}/linux", 'linux/delete.raw'

stub_api :get, 'wol', WORKING_IP, 'get.raw'
stub_api :post, 'wol', WORKING_IP, 'post.raw'

stub_api :get, 'rdns', WORKING_IP, 'get_with_ip.raw'
stub_api :post, 'rdns', WORKING_IP, 'post_with_ip.raw', ptr: 'testen.de'
stub_api :delete, 'rdns', WORKING_IP, 'delete_with_ip.raw'

stub_api :get, 'ip', nil, 'get.raw'
stub_api :get, 'ip', nil, 'get_with_server_ip.raw', server_ip: WORKING_IP
stub_api :get, 'ip', WORKING_IP, 'get_with_ip.raw'
stub_api :post, 'ip', WORKING_IP, 'post_activate_with_data.raw',
         traffic_warnings: 'true', traffic_monthly: TRAFFIC_LIMIT_IN_GIGABYTE
stub_api :post, 'ip', WORKING_IP, 'post_deactivate_with_data.raw',
         traffic_warnings: 'false'

stub_api :get, 'subnet', nil, 'get.raw'
stub_api :get, 'subnet', nil, 'get_with_server_ip.raw', server_ip: WORKING_IP
stub_api :get, 'subnet', WORKING_SUBNET_IP, 'get_with_subnet_ip.raw'
stub_api :post, 'subnet', WORKING_SUBNET_IP, 'post_activate_with_data.raw',
         { traffic_warnings: 'true', traffic_monthly: TRAFFIC_LIMIT_IN_GIGABYTE }, 'ip'
stub_api :post, 'subnet', WORKING_SUBNET_IP, 'post_deactivate_with_data.raw',
         { traffic_warnings: 'false' }, 'ip'

stub_api :get, 'server', nil, 'get.raw'
stub_api :get, 'server', WORKING_IP, 'get_with_server_ip.raw'
stub_api :post, 'server', WORKING_IP, 'post_with_server_name.raw',
         server_name: 'krautchan100'

stub_api :post, 'traffic', nil, 'post_with_one_ip_and_one_subnet_day.raw',
         ip: [WORKING_IP], subnet: [WORKING_SUBNET_IP],
         from: '2010-10-10T01', to: '2010-10-10T10', type: 'day'
stub_api :post, 'traffic', nil, 'post_with_two_ips_and_no_subnet_month.raw',
         ip: [WORKING_IP, WORKING_IP_2], subnet: [''],
         from: '2010-09-01', to: '2010-10-01', type: 'month'
stub_api :post, 'traffic', nil, 'post_with_two_subnets_and_no_ip_year.raw',
         ip: [''], subnet: [WORKING_SUBNET_IP, WORKING_SUBNET_IP_2],
         from: '2010-01', to: '2010-10', type: 'year'

stub_api :get, 'failover', nil, 'get.raw'
stub_api :get, 'failover', FAILOVER_IP, 'get_with_failover_ip.raw'
stub_api :post, 'failover', FAILOVER_IP, 'post_with_active_server_ip.raw',
         active_server_ip: WORKING_IP_2
end
