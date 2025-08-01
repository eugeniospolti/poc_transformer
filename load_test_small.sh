#!/bin/bash

# Small load test script for XML to JSON Transformer API
# Usage: ./load_test_small.sh

BASE_URL="http://localhost:4000"
TARGET_URL="https://www.filesampleshub.com/download/code/xml/sample1.xml"
TOTAL_REQUESTS=100
CONCURRENT_REQUESTS=10

echo "🚀 Starting small load test with $TOTAL_REQUESTS requests"
echo "📊 Target URL: $TARGET_URL"
echo "⚡ Concurrent requests: $CONCURRENT_REQUESTS"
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

# Function to send a single request
send_request() {
    local request_id=$1
    local response=$(curl -s -w "%{http_code}|%{time_total}" \
        -X POST "$BASE_URL/api/transform" \
        -H "Content-Type: application/json" \
        -d @"$PAYLOAD_FILE" \
        --max-time 30)
    
    local status_code=$(echo "$response" | cut -d'|' -f1)
    local time_total=$(echo "$response" | cut -d'|' -f2)
    
    if [ "$status_code" = "200" ]; then
        echo "SUCCESS|$request_id|$time_total"
    else
        echo "FAILED|$request_id|$time_total|$status_code"
    fi
}

# Export function for parallel processing
export -f send_request
export BASE_URL
export PAYLOAD_FILE

# Run the load test using parallel
start_time=$(date +%s.%N)

# Create a sequence of request IDs and run them in parallel
seq 1 $TOTAL_REQUESTS | parallel -j $CONCURRENT_REQUESTS send_request {} > /tmp/load_test_results.txt

end_time=$(date +%s.%N)

# Calculate duration
duration=$(echo "$end_time - $start_time" | bc -l)

# Analyze results
echo ""
echo "📊 Load Test Results"
echo "=================="

total_requests=$TOTAL_REQUESTS
successful=$(grep -c "^SUCCESS" /tmp/load_test_results.txt)
failed=$(grep -c "^FAILED" /tmp/load_test_results.txt)

echo "Total requests: $total_requests"
echo "Successful: $successful"
echo "Failed: $failed"

if [ $total_requests -gt 0 ]; then
    success_rate=$(echo "scale=2; $successful * 100 / $total_requests" | bc -l)
    echo "Success rate: ${success_rate}%"
fi

echo "Duration: ${duration}s"
rps=$(echo "scale=2; $total_requests / $duration" | bc -l)
echo "Requests per second: $rps"

echo "⏰ End time: $(date)"

# Show sample results
if [ $failed -gt 0 ]; then
    echo ""
    echo "❌ Sample failures:"
    head -5 /tmp/load_test_results.txt | grep "^FAILED" | head -5
fi

if [ $successful -gt 0 ]; then
    echo ""
    echo "✅ Sample successes:"
    head -5 /tmp/load_test_results.txt | grep "^SUCCESS" | head -5
fi

# Cleanup
rm -f "$PAYLOAD_FILE"
rm -f /tmp/load_test_results.txt

echo ""
echo "Load test completed!" 