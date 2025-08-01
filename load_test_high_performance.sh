#!/bin/bash

# High Performance Load Test Script for XML to JSON Transformer API
# Usage: ./load_test_high_performance.sh

BASE_URL="http://localhost:4000"
TARGET_URL="https://www.filesampleshub.com/download/code/xml/sample1.xml"
TOTAL_REQUESTS=10000
CONCURRENT_REQUESTS=200  # Increased concurrency

echo "🚀 Starting HIGH PERFORMANCE load test"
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
echo "Starting high-performance async load test..."

# Create a temporary file for the payload with async parameter
PAYLOAD_FILE=$(mktemp)
echo "{\"url\":\"$TARGET_URL\",\"async\":\"true\"}" > "$PAYLOAD_FILE"

# Initialize counters
successful=0
failed=0
start_time=$(date +%s.%N)

# Function to send multiple requests in parallel
send_batch_requests() {
    local batch_size=$1
    local start_id=$2
    
    for i in $(seq $start_id $((start_id + batch_size - 1))); do
        # Send request with optimized curl settings
        response=$(curl -s -w "|%{http_code}|%{time_total}" \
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
            echo "SUCCESS|$i"
        else
            echo "FAILED|$i|$status_code"
        fi
    done
}

# Export function for parallel processing
export -f send_batch_requests
export BASE_URL
export PAYLOAD_FILE

# Calculate batch size for optimal concurrency
BATCH_SIZE=50
TOTAL_BATCHES=$((TOTAL_REQUESTS / BATCH_SIZE))

echo "📊 Processing $TOTAL_BATCHES batches of $BATCH_SIZE requests each..."

# Process requests in batches for better performance
for batch in $(seq 1 $TOTAL_BATCHES); do
    start_id=$(((batch - 1) * BATCH_SIZE + 1))
    
    # Send batch requests in parallel
    seq 1 $CONCURRENT_REQUESTS | xargs -I {} -P $CONCURRENT_REQUESTS bash -c "send_batch_requests $BATCH_SIZE $start_id" > /tmp/batch_${batch}_results.txt
    
    # Process batch results
    batch_successful=$(grep -c "^SUCCESS" /tmp/batch_${batch}_results.txt)
    batch_failed=$(grep -c "^FAILED" /tmp/batch_${batch}_results.txt)
    
    successful=$((successful + batch_successful))
    failed=$((failed + batch_failed))
    
    echo "Batch $batch/$TOTAL_BATCHES: $batch_successful success, $batch_failed failed"
    
    # Small delay between batches to prevent overwhelming
    sleep 0.1
done

end_time=$(date +%s.%N)

# Calculate duration
duration=$(echo "$end_time - $start_time" | bc -l)

# Analyze results
echo ""
echo "📊 High Performance Load Test Results"
echo "==================================="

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
    fi
fi

echo "⏰ End time: $(date)"

# Performance tips
echo ""
echo "💡 Performance Optimization Tips:"
echo "   • Increased Oban queue concurrency to 50"
echo "   • Optimized database connection pool to 20"
echo "   • Enhanced Finch HTTP client pool to 50 connections"
echo "   • Batch processing for better throughput"
echo "   • Keep-alive connections for HTTP requests"

# Check background job status
echo ""
echo "📋 Background Job Status"
echo "======================="
echo "Check job status at: http://localhost:4000/jobs"
echo "Note: Async jobs are processed in the background by Oban workers"

# Cleanup
rm -f "$PAYLOAD_FILE" /tmp/batch_*_results.txt

echo ""
echo "High-performance load test completed!"
echo "💡 Jobs are being processed in the background. Check /jobs for status." 