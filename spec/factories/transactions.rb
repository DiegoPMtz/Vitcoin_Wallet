FactoryBot.define do
  factory :transaction do
    from_address { "d49ad86b66d891a9d088f92b1b2f27d14ee54074df8d982e4b11cd4e9272ccc8" }
    to_address { "76b2bcae3867027daf4dc1c9cc9ff2bb9a4ae39107eebab4678f9ddaac40a218" }
    amount { 100_000_000 }
    nonce { 0 }
    signature { "pNqvKDiYn+UlAKsU1qWVsg2ATAOOQYGqmLpfWeh5zQtkdNY018MdtL0E0lcypQa1FQLsTxlbbgfOK6P/kPQZ7Q==" }
    signed_data { "M2M3YWI0YjI1MjAzYTgxNzNlZTcyYjE1YTA4NTM2OTAwNzk4ZjhkZjNjOTQ2ZTJiZmEwYWNmYmRjN2NlMzVjNzhmYmY2ZmI2NTU2Mjg0MjExMzJmOGRiZmVhNWMxNzY2NzhiMDg5OTgwMzZmMDhkMDdlNGVlZjlkNDM2MWJlYjE7NzZiMmJjYWUzODY3MDI3ZGFmNGRjMWM5Y2M5ZmYyYmI5YTRhZTM5MTA3ZWViYWI0Njc4ZjlkZGFhYzQwYTIxODsxMDAwMDAwMDA7MA==_pNqvKDiYn+UlAKsU1qWVsg2ATAOOQYGqmLpfWeh5zQtkdNY018MdtL0E0lcypQa1FQLsTxlbbgfOK6P/kPQZ7Q==" }
  end
end
