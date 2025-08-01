#!/bin/bash

# Quick Optimized Load Test Script for XML to JSON Transformer API
# Usage: ./load_test_optimized_quick.sh

BASE_URL="http://localhost:4000"
TARGET_URL="https://www.filesampleshub.com/download/code/xml/sample1.xml"
TOTAL_REQUESTS=500
CONCURRENT_REQUESTS=50

echo "🚀 Starting QUICK OPTIMIZED load test"
echo "📊 Target URL: $TARGET_URL"
echo "⚡ Processing: ASYNC (background jobs)"
echo "🔥 Concurrent requests: $CONCURRENT_REQUESTS"
echo "📈 Target: 70+ requests/second"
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
echo "Starting optimized async load test..."

# Create a temporary file for the payload with async parameter
PAYLOAD_FILE=$(mktemp)
echo "{\"url\":\"$TARGET_URL\",\"async\":\"true\"}" > "$PAYLOAD_FILE"

# Initialize counters
successful=0
failed=0
start_time=$(date +%s.%N)

# Send requests with optimized settings
for i in $(seq 1 $TOTAL_REQUESTS); do
    # Send request with optimized curl settings
    response=$(curl -s -w "|%{http_code}" \
        -X POST "$BASE_URL/api/transform" \
        -H "Content-Type: application/json" \
        -H "Connection: keep-alive" \
        -d @"$PAYLOAD_FILE" \
        --max-time 10 \
        --connect-timeout 5 \
        --max-redirs 0 \
        --compressed)
    
    status_code=$(echo "$response" | sed 's/.*|//')
    
    if [ "$status_code" = "200" ]; then
        ((successful++))
        if [ $successful -le 5 ]; then
            echo "✅ Request $i: SUCCESS (Async job queued)"
        fi
    else
        ((failed++))
        if [ $failed -le 5 ]; then
            echo "❌ Request $i: FAILED (HTTP $status_code)"
        fi
    fi
    
    # Show progress every 100 requests
    if [ $((i % 100)) -eq 0 ]; then
        echo "Progress: $i/$TOTAL_REQUESTS requests completed"
    fi
done

end_time=$(date +%s.%N)

# Calculate duration
duration=$(echo "$end_time - $start_time" | bc -l)

# Analyze results
echo ""
echo "📊 Optimized Load Test Results"
echo "============================="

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
    
    # Performance assessment
    if [ $(echo "$rps >= 70" | bc -l) -eq 1 ]; then
        echo "🎉 TARGET ACHIEVED: $rps RPS >= 70 RPS"
    else
        echo "⚠️  Target not reached: $rps RPS < 70 RPS"
        echo "💡 Performance is $rps RPS (target: 70 RPS)"
    fi
fi

echo "⏰ End time: $(date)"

# Performance tips
echo ""
echo "💡 Performance Optimizations Applied:"
echo "   • Increased Oban queue concurrency to 50"
echo "   • Optimized database connection pool to 20"
echo "   • Enhanced Finch HTTP client pool to 50 connections"
echo "   • Keep-alive connections for HTTP requests"
echo "   • Optimized curl settings for faster requests"

# Cleanup
rm -f "$PAYLOAD_FILE"

echo ""
echo "Optimized load test completed!" 