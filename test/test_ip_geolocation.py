from cloud_resume_backend.utils.ip_geolocation import get_geolocation
from faker import Faker

Faker.seed(0)
fake = Faker()

class TestIPGeolocation:
  ipv4_address = fake.ipv4_public()
  ipv6_address = fake.ipv6(network=False)
  invalid_address = "123.456"

  ipv4_response = get_geolocation(ipv4_address)
  ipv6_response = get_geolocation(ipv6_address)
  invalid_address_response = get_geolocation(invalid_address)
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

  def test_ipv4_has_string_data_types(self):
    response_data = self.ipv4_response.copy()
    del response_data["lat"]
    del response_data["lon"]

    assert all([type(value) == str for value in response_data.values()])

  def test_ipv4_coordinates_are_float(self):
    coordinates_data = [self.ipv4_response['lat'], self.ipv4_response['lon']]
    assert all([type(value) in [int, float] for value in coordinates_data])

  def test_ipv6_returns_dict(self):
    assert type(self.ipv6_response) == dict

  def test_ipv6_has_response_keys(self):
    assert set(self.ipv6_response.keys()) == self.expected_response_keys

  def test_ipv6_has_no_nan(self):
    assert all(map(lambda x: x is not None, self.ipv6_response))

  def test_ipv6_has_string_data_types(self):
    response_data = self.ipv6_response.copy()
    del response_data["lat"]
    del response_data["lon"]

    assert all([type(value) == str for value in response_data.values()])

  def test_ipv6_coordinates_are_float(self):
    coordinates_data = [self.ipv6_response['lat'], self.ipv6_response['lon']]
    assert all([type(value) in [int, float] for value in coordinates_data])

  def test_invalid_address_returns_dict(self):
    assert type(self.invalid_address_response) == dict

  def test_invalid_address_returns_empty_dict(self):
    assert len(self.invalid_address_response) == 0

  def test_none_returns_dict(self):
    assert type(self.no_address_response) == dict

  def test_none_returns_empty_dict(self):
    assert len(self.no_address_response) == 0