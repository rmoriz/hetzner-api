# Changelog

## 2.0.0.beta.1 (2026-12-15)

Testing prerelease for the next major version.

### Added

- Complete Hetzner Robot Webservice coverage:
  - Server, IP, and subnet cancellations
  - Separate IP and subnet MAC address management
  - Failover routing deletion
  - rDNS listing and filtering
  - Boot rescue/linux last-status endpoints and authorized SSH keys
  - SSH key management
  - Server ordering, server market, add-ons, and currency
  - Storage Box, snapshots, snapshot plans, and subaccounts
  - Firewall configuration and templates
  - vSwitch management and server membership

### Changed

- Added Ruby 4 support and set the minimum Ruby version to 3.3.
- Modernized dependencies and test tooling (HTTParty 0.25, RSpec 3, WebMock, SimpleCov, Cucumber 12, Aruba 3).
- Migrated test suite from FakeWeb to WebMock and removed Coveralls.
- Updated CLI XML output for current `xml-simple` behavior.

### Compatibility

- Existing public methods and legacy Robot API methods remain available for backwards compatibility.
