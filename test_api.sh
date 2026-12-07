#!/bin/bash
BASE_URL="https://ob-park-backend.onrender.com"

echo "1. Registering dummy user..."
REGISTER_RES=$(curl -s -X POST "$BASE_URL/auth/register" \
  -H "Content-Type: application/json" \
  -d '{"email": "test1@example.com", "password": "password123", "name": "Test User"}')

TOKEN=$(echo $REGISTER_RES | grep -o '"accessToken":"[^"]*' | grep -o '[^"]*$')

if [ -z "$TOKEN" ]; then
  echo "User might already exist. Logging in..."
  LOGIN_RES=$(curl -s -X POST "$BASE_URL/auth/login" \
    -H "Content-Type: application/json" \
    -d '{"email": "test1@example.com", "password": "password123"}')
  TOKEN=$(echo $LOGIN_RES | grep -o '"accessToken":"[^"]*' | grep -o '[^"]*$')
fi

echo "Access Token: $TOKEN"

echo "2. Updating Profile (Sending firstName, lastName, and name)..."
curl -s -X PATCH "$BASE_URL/users/profile" \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"firstName": "Vivek", "lastName": "Singh", "name": "Vivek Singh"}' | jq

echo "3. Fetching Profile (/users/me)..."
curl -s -X GET "$BASE_URL/users/me" \
  -H "Authorization: Bearer $TOKEN" | jq
