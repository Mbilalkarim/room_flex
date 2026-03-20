#!/bin/bash

# Add Herd to PATH
# Setup robust PHP environment
HERD_PHP="/Users/apple/Library/Application Support/Herd/bin/php82"
mkdir -p tmp_bin
ln -sf "$HERD_PHP" tmp_bin/php
export PATH="$(pwd)/tmp_bin:$PATH"

# Start Laravel API
echo "Starting Laravel API on port 8000..."
cd room_flex_api && php artisan serve --port=8000 &
API_PID=$!

# Start React Admin
echo "Starting React Admin Panel..."
cd room_flex_admin && npm run dev &
ADMIN_PID=$!

echo "Services started:"
echo "  - API: http://127.0.0.1:8000"
echo "  - Admin: http://localhost:5173 (check output for actual URL)"
echo "Press Ctrl+C to stop."

# Wait for all background processes
wait
