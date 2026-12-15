# Robot API modernization, Ruby 4 support, and endpoint coverage

## Intent and why

`hetzner-api` is a Ruby client for the Hetzner Robot Webservice
(`https://robot-ws.your-server.de`). The gem is pinned to a Ruby 2-era
dependency stack and cannot be installed or tested on Ruby 4. Its API
coverage also predates a large part of the current Robot Webservice:
the current documentation adds cancellations, MAC management, SSH keys,
ordering, Storage Box, firewall, vSwitch, failover deletion, and `last`
boot queries.

The goal is to make the gem installable and green on Ruby 4, update its
dependencies, and expose all resource groups documented in the current
Robot Webservice documentation while preserving the existing public API.

## Goals

- Install, load, and pass the test suite on Ruby 4 (and modern Ruby 3.x
  where dependencies allow).
- Replace dead Ruby-2-era development dependencies:
  - `httparty ~> 0.14.0` -> current `httparty` (0.25.x line).
  - `rspec ~> 2.12` -> current RSpec 3.
  - `fakeweb` -> `webmock`.
  - `coveralls` -> `simplecov` (or remove if not useful).
  - modern `rake`, `cucumber`, and `aruba` compatible with Ruby 4.
  - remove deprecated gemspec fields (`rubyforge_project`,
    `required_rubygems_version`, obsolete `jruby-openssl` handling).
- Add an explicit `required_ruby_version` and test/CI coverage for Ruby 4.
- Add every Robot Webservice endpoint and HTTP verb documented at
  `https://robot.your-server.de/doc/webservice/en.html`.
- Keep existing method names and request behavior working; add new
  methods rather than breaking old callers.
- Update README for Ruby 4 and the new API surface.

## Non-goals

- Do not migrate to the Hetzner Cloud API (`docs.hetzner.cloud`); this
  gem remains a Robot Webservice client.
- Do not remove currently exposed legacy methods even where the Robot
  docs mark them deprecated (for example traffic warnings, or `plesk`
  boot support), because existing callers may depend on them.
- Do not change the basic authentication model or CLI credential flow.

## Constraints

- Existing methods are used by callers and must remain compatible.
- Robot Webservice request parameters use
  `application/x-www-form-urlencoded`, including nested bracket keys for
  firewall rules and array parameters for traffic, keys, addons, and
  vSwitch servers.
- Some Robot responses need Ruby 4 stdlib requires that were previously
  implicit (for example `date` for `DateTime`).

## Approach

In-place modernization plus one new `Hetzner::API` module per new Robot
resource group. Shared request helpers remain in the main `Hetzner::API`
class. New modules are mixed into `Hetzner::API` in `lib/hetzner-api.rb`
just like the existing modules.

Why not a rewrite: the existing HTTParty-based abstraction and method
naming are small and stable; preserving them keeps the change reviewable
and backwards compatible. Why not a Cloud API client: confirmed out of
scope with the user.

## Detailed design

### Dependencies and Ruby 4

- `hetzner-api.gemspec`:
  - runtime dependencies: modern `httparty`, `thor`, `json`,
    `xml-simple`;
  - `required_ruby_version >= 3.1` (or the minimum supported by the
    final dependency set), explicitly compatible with Ruby 4;
  - drop deprecated RubyForge/JRuby fields.
- `Gemfile`:
  - development/test: modern `rake`, `rspec`, `webmock`, `simplecov`,
    `cucumber`, `aruba`; remove `fakeweb` and `coveralls`.
- Code fixes for Ruby 4:
  - require `date` where `DateTime` is used;
  - replace any removed Kernel/File/Object methods found during test runs;
  - ensure `perform_put` and other request helpers send form data and
    Basic Auth consistently.
- Tests:
  - migrate RSpec 2 syntax (`should`, `be_true`, `be_false`,
    `have_at_least`) to RSpec 3 expectations;
  - replace FakeWeb stubs with WebMock equivalents preserving exact URL,
    verb, and query matching;
  - update Cucumber/Aruba setup and features to versions that run on
    Ruby 4;
  - run `bundle exec rake test` on Ruby 4.0 (and 4.1 if available).

### Request encoding

Add a small recursive parameter encoder in the shared API layer so
nested hashes/arrays are emitted as `rules[input][0][field]` style keys
for firewall and other bracket-structured Robot inputs, while keeping
existing endpoints' query strings unchanged. `perform_post` / `perform_put`
will continue to accept the existing `:query` style options.

### Robot endpoint coverage

Existing groups keep their methods and gain missing verbs/fields:

- **Server** (`lib/hetzner/api/server.rb` or new
  `server_cancellation.rb`):
  - `server_cancellation?(server_number)`
  - `cancel_server!(server_number, cancellation_date, options = {})`
  - `withdraw_server_cancellation!(server_number)`
- **IP** (`lib/hetzner/api/ip.rb`):
  - `ip_mac?(ip)`, `set_ip_mac!(ip)`, `delete_ip_mac!(ip)`
  - `ip_cancellation?(ip)`, `cancel_ip!(ip, cancellation_date)`,
    `withdraw_ip_cancellation!(ip)`
  - keep deprecated traffic warning `ip!` methods.
- **Subnet** (`lib/hetzner/api/subnet.rb`):
  - `subnet_mac?(ip)`, `set_subnet_mac!(ip, mac)`,
    `delete_subnet_mac!(ip)`
  - `subnet_cancellation?(ip)`, `cancel_subnet!(ip, cancellation_date)`,
    `withdraw_subnet_cancellation!(ip)`
  - keep deprecated traffic warning `subnet!` methods.
- **Reset**: existing `reset?` / `reset!` continues to work with all
  documented reset types (`power`, `power_long`, `sw`, `hw`, `man`).
- **Failover** (`lib/hetzner/api/failover.rb`):
  - add `delete_failover!(failover_ip)` (`DELETE /failover/{ip}`).
- **Boot**:
  - Rescue: add optional `keyboard` / `authorized_key` support to
    `enable_rescue!` without breaking the current 2-3 argument calls;
    add `boot_rescue_last?(ip)` (`GET .../rescue/last`).
  - Linux: add optional `authorized_key` support to `boot_linux!`;
    add `boot_linux_last?(ip)` (`GET .../linux/last`).
  - keep existing VNC, Windows, Plesk methods.
- **rDNS** (`lib/hetzner/api/rdns.rb`):
  - add `rdns_list?(server_ip = nil)` (`GET /rdns`, optional
    `server_ip` filter); keep existing per-IP methods.
- **SSH keys** (`lib/hetzner/api/key.rb`):
  - `keys?`, `key?(fingerprint)`, `add_key!(name, data)`,
    `update_key!(fingerprint, name)`, `delete_key!(fingerprint)`.
- **Server ordering** (`lib/hetzner/api/order.rb`):
  - server products: `order_server_products?(options = {})`,
    `order_server_product?(product_id)`;
  - server transactions: `server_orders?`,
    `server_order?(transaction_id)`,
    `order_server!(options = {})`;
  - server market: `server_market_products?`,
    `server_market_product?(product_id)`,
    `server_market_orders?`, `server_market_order?(transaction_id)`,
    `order_server_market!(options = {})`;
  - addons: `server_addon_products?(server_number)`,
    `server_addon_orders?`, `server_addon_order?(transaction_id)`,
    `order_server_addon!(options = {})`;
  - `order_currency?`.
- **Storage Box** (`lib/hetzner/api/storage_box.rb`):
  - box info/update: `storage_boxes?(options = {})`, `storage_box?(id)`,
    `update_storage_box!(id, options = {})`,
    `reset_storage_box_password!(id, password = nil)`;
  - snapshots: `storage_box_snapshots?(id)`,
    `create_storage_box_snapshot!(id)`,
    `delete_storage_box_snapshot!(id, snapshot_name)`,
    `revert_storage_box_snapshot!(id, snapshot_name)`,
    `comment_storage_box_snapshot!(id, snapshot_name, comment)`;
  - snapshot plan: `storage_box_snapshot_plan?(id)`,
    `update_storage_box_snapshot_plan!(id, options = {})`;
  - subaccounts: `storage_box_subaccounts?(id)`,
    `create_storage_box_subaccount!(id, options = {})`,
    `update_storage_box_subaccount!(id, username, options = {})`,
    `delete_storage_box_subaccount!(id, username)`,
    `reset_storage_box_subaccount_password!(id, username, password = nil)`.
- **Firewall** (`lib/hetzner/api/firewall.rb`):
  - `firewall?(server_id)`, `update_firewall!(server_id, options = {})`,
    `delete_firewall!(server_id)`;
  - templates: `firewall_templates?`, `firewall_template?(template_id)`,
    `create_firewall_template!(options = {})`,
    `update_firewall_template!(template_id, options = {})`,
    `delete_firewall_template!(template_id)`.
- **vSwitch** (`lib/hetzner/api/vswitch.rb`):
  - `vswitches?`, `vswitch?(id)`, `create_vswitch!(name, vlan)`,
    `update_vswitch!(id, options = {})`,
    `cancel_vswitch!(id, cancellation_date)`,
    `add_vswitch_servers!(id, servers)`,
    `remove_vswitch_servers!(id, servers)`.

All new methods return the existing HTTParty response object unchanged.
Input hashes are passed through as Robot API parameters, with array
values encoded in the documented `param[]` form.

### Tests and fixtures

- Keep existing specs and fixtures as the backward-compatibility suite,
  converted to RSpec 3 + WebMock.
- Add spec files per new resource group. Each endpoint test should assert
  the HTTP verb, path, and important query/form parameters, plus basic
  response parsing. New stubs can use compact inline JSON responses
  where a full fixture adds no value.
- Add explicit encoding tests for array parameters and nested firewall
  `rules[input][0][...]` parameters.
- Update Cucumber feature support to current Aruba/Cucumber and ensure
  `rake test` passes.

### Documentation

- Update `README.rdoc`: Ruby requirement, modern dependency/setup
  instructions, new endpoint groups with short examples, and a note
  about deprecated Robot endpoints that remain for compatibility.
- Update `.travis.yml` or replace it with a modern CI definition only if
  it can be done without inventing infrastructure; at minimum document
  and verify Ruby 4 locally.

## Calls made

- API scope: Robot Webservice only (user selected).
- Coverage: all documented Robot resource groups (user selected).
- Legacy methods stay for compatibility even when the Robot docs mark
  them deprecated.
- New method names follow the existing `?` (query) / `!` (mutation)
  convention; low-level input hashes are passed through rather than
  inventing validation for every field.
