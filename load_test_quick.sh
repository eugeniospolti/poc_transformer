#!/bin/bash

# Quick load test script for XML to JSON Transformer API
# Usage: ./load_test_quick.sh

BASE_URL="http://localhost:4000"
TARGET_URL="https://www.filesampleshub.com/download/code/xml/sample1.xml"
TOTAL_REQUESTS=100

echo "🚀 Starting quick load test with $TOTAL_REQUESTS requests"
echo "📊 Target URL: $TARGET_URL"
echo "⏰ Start time: $(date)"
echo ""

# Test API status first
echo "Testing API status..."
if curl -s "$BASE_URL/api/status" > /dev/null; then
    echo "✅ API is responding"
else
    echo "❌ API is not responding"
    exit 1
fi

echo ""
echo "Starting load test..."

# Create a temporary file for the payload
PAYLOAD_FILE=$(mktemp)
echo "{\"url\":\"$TARGET_URL\"}" > "$PAYLOAD_FILE"

# Initialize counters
successful=0
failed=0
start_time=$(date +%s.%N)

# Send requests
for i in $(seq 1 $TOTAL_REQUESTS); do
    # Send request and capture response with status code
    response=$(curl -s -w "|%{http_code}" \
        -X POST "$BASE_URL/api/transform" \
        -H "Content-Type: application/json" \
        -d @"$PAYLOAD_FILE" \
        --max-time 30)
    
    # Extract status code (after the |)
    status_code=$(echo "$response" | sed 's/.*|//')
    
    if [ "$status_code" = "200" ]; then
        ((successful++))
        if [ $successful -le 5 ]; then
            echo "✅ Request $i: SUCCESS"
        fi
    else
        ((failed++))
        if [ $failed -le 5 ]; then
            echo "❌ Request $i: FAILED (HTTP $status_code)"
        fi
    fi
done

end_time=$(date +%s.%N)

# Calculate duration
duration=$(echo "$end_time - $start_time" | bc -l)

# Analyze results
echo ""
echo "📊 Load Test Results"
echo "=================="

echo "Total requests: $TOTAL_REQUESTS"
echo "Successful: $successful"
echo "Failed: $failed"

if [ $TOTAL_REQUESTS -gt 0 ]; then
    success_rate=$(echo "scale=2; $successful * 100 / $TOTAL_REQUESTS" | bc -l)
    echo "Success rate: ${success_rate}%"
fi

echo "Duration: ${duration}s"
if [ $(echo "$duration > 0" | bc -l) -eq 1 ]; then
    rps=$(echo "scale=2; $TOTAL_REQUESTS / $duration" | bc -l)
    echo "Requests per second: $rps"
fi

echo "⏰ End time: $(date)"

# Cleanup
rm -f "$PAYLOAD_FILE"

echo ""
echo "Load test completed!" 