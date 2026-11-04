from cloud_resume_backend.utils.ip_geolocation import get_geolocation
from faker import Faker

Faker.seed(0)
fake = Faker()

class TestIPGeolocation:
  ipv4_address = fake.ipv4_public()
  ipv6_address = fake.ipv6(network=False)

  ipv4_response = get_geolocation(ipv4_address)
  ipv6_response = get_geolocation(ipv6_address)
  no_address_response = get_geolocation(None)

  expected_response_keys = {
    "country",
    "countryCode",
    "region",
    "regionName",
    "city",
    "zip",
    "lat",
    "lon",
    "timezone"
  }

  def test_ipv4_returns_dict(self):
    assert type(self.ipv4_response) == dict

  def test_ipv4_has_response_keys(self):
    assert set(self.ipv4_response.keys()) == self.expected_response_keys

  def test_ipv4_has_no_nan(self):
    assert all(map(lambda x: x is not None, self.ipv4_response))

  def test_ipv6_returns_dict(self):
    assert type(self.ipv6_response) == dict

  def test_ipv6_has_response_keys(self):
    assert set(self.ipv6_response.keys()) == self.expected_response_keys

  def test_ipv6_has_no_nan(self):
    assert all(map(lambda x: x is not None, self.ipv6_response))

  def test_none_returns_dict(self):
    assert type(self.no_address_response) == dict

  def test_none_returns_empty_dict(self):
    assert len(self.no_address_response) == 0