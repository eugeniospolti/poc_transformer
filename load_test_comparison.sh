#!/bin/bash

# Comparison load test script for XML to JSON Transformer API
# Usage: ./load_test_comparison.sh

BASE_URL="http://localhost:4000"
TARGET_URL="https://www.filesampleshub.com/download/code/xml/sample1.xml"
TEST_REQUESTS=500

echo "🔬 Load Test Comparison: Sync vs Async"
echo "====================================="
echo "📊 Target URL: $TARGET_URL"
echo "📈 Test requests: $TEST_REQUESTS each"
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
echo "🚀 Starting SYNC load test..."

# Create payload for sync test
SYNC_PAYLOAD=$(mktemp)
echo "{\"url\":\"$TARGET_URL\"}" > "$SYNC_PAYLOAD"

# Sync test
sync_successful=0
sync_failed=0
sync_start=$(date +%s.%N)

for i in $(seq 1 $TEST_REQUESTS); do
    response=$(curl -s -w "|%{http_code}" \
        -X POST "$BASE_URL/api/transform" \
        -H "Content-Type: application/json" \
        -d @"$SYNC_PAYLOAD" \
        --max-time 30)
    
    status_code=$(echo "$response" | sed 's/.*|//')
    
    if [ "$status_code" = "200" ]; then
        ((sync_successful++))
    else
        ((sync_failed++))
    fi
    
    if [ $((i % 100)) -eq 0 ]; then
        echo "Sync progress: $i/$TEST_REQUESTS"
    fi
done

sync_end=$(date +%s.%N)
sync_duration=$(echo "$sync_end - $sync_start" | bc -l)

echo ""
echo "🚀 Starting ASYNC load test..."

# Create payload for async test
ASYNC_PAYLOAD=$(mktemp)
echo "{\"url\":\"$TARGET_URL\",\"async\":\"true\"}" > "$ASYNC_PAYLOAD"

# Async test
async_successful=0
async_failed=0
async_start=$(date +%s.%N)

for i in $(seq 1 $TEST_REQUESTS); do
    response=$(curl -s -w "|%{http_code}" \
        -X POST "$BASE_URL/api/transform" \
        -H "Content-Type: application/json" \
        -d @"$ASYNC_PAYLOAD" \
        --max-time 30)
    
    status_code=$(echo "$response" | sed 's/.*|//')
    
    if [ "$status_code" = "200" ]; then
        ((async_successful++))
    else
        ((async_failed++))
    fi
    
    if [ $((i % 100)) -eq 0 ]; then
        echo "Async progress: $i/$TEST_REQUESTS"
    fi
done

async_end=$(date +%s.%N)
async_duration=$(echo "$async_end - $async_start" | bc -l)

# Calculate performance metrics
sync_rps=$(echo "scale=2; $TEST_REQUESTS / $sync_duration" | bc -l)
async_rps=$(echo "scale=2; $TEST_REQUESTS / $async_duration" | bc -l)
speedup=$(echo "scale=2; $async_rps / $sync_rps" | bc -l)

# Display results
echo ""
echo "📊 Load Test Comparison Results"
echo "=============================="
echo ""
echo "🔄 SYNC Processing:"
echo "   Total requests: $TEST_REQUESTS"
echo "   Successful: $sync_successful"
echo "   Failed: $sync_failed"
echo "   Duration: ${sync_duration}s"
echo "   Requests/second: $sync_rps"
echo ""
echo "⚡ ASYNC Processing:"
echo "   Total requests: $TEST_REQUESTS"
echo "   Successful: $async_successful"
echo "   Failed: $async_failed"
echo "   Duration: ${async_duration}s"
echo "   Requests/second: $async_rps"
echo ""
echo "🏆 Performance Comparison:"
echo "   Speedup: ${speedup}x faster with async"
echo "   Time saved: $(echo "scale=2; $sync_duration - $async_duration" | bc -l)s"
echo ""
echo "💡 Key Benefits of Async Processing:"
echo "   • Immediate response to client"
echo "   • Better scalability under load"
echo "   • Background job processing"
echo "   • Non-blocking API calls"
echo ""
echo "📋 Check background jobs at: http://localhost:4000/jobs"

# Cleanup
rm -f "$SYNC_PAYLOAD" "$ASYNC_PAYLOAD"

echo ""
echo "Comparison test completed!" 