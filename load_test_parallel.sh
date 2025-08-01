#!/bin/bash

# Parallel Load Test Script for XML to JSON Transformer API
# Usage: ./load_test_parallel.sh

BASE_URL="http://localhost:4000"
TARGET_URL="https://www.filesampleshub.com/download/code/xml/sample1.xml"
TOTAL_REQUESTS=1000
PROCESSES=10  # Number of parallel processes

echo "🚀 Starting PARALLEL load test"
echo "📊 Target URL: $TARGET_URL"
echo "⚡ Processing: ASYNC (background jobs)"
echo "🔥 Parallel processes: $PROCESSES"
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
echo "Starting parallel async load test..."

# Create a temporary file for the payload with async parameter
PAYLOAD_FILE=$(mktemp)
echo "{\"url\":\"$TARGET_URL\",\"async\":\"true\"}" > "$PAYLOAD_FILE"

# Function to send requests in a process
send_requests_process() {
    local process_id=$1
    local requests_per_process=$((TOTAL_REQUESTS / PROCESSES))
    local start_id=$((process_id * requests_per_process))
    local end_id=$((start_id + requests_per_process - 1))
    
    local successful=0
    local failed=0
    
    for i in $(seq $start_id $end_id); do
        # Send request with optimized curl settings
        response=$(curl -s -w "|%{http_code}" \
            -X POST "$BASE_URL/api/transform" \
            -H "Content-Type: application/json" \
            -H "Connection: keep-alive" \
            -d @"$PAYLOAD_FILE" \
            --max-time 5 \
            --connect-timeout 3 \
            --max-redirs 0 \
            --compressed \
            --silent)
        
        status_code=$(echo "$response" | sed 's/.*|//')
        
        if [ "$status_code" = "200" ]; then
            ((successful++))
        else
            ((failed++))
        fi
    done
    
    echo "$successful|$failed" > /tmp/process_${process_id}_results.txt
}

# Export function for parallel processing
export -f send_requests_process
export BASE_URL
export PAYLOAD_FILE
export TOTAL_REQUESTS
export PROCESSES

# Start time
start_time=$(date +%s.%N)

# Start parallel processes
for process in $(seq 1 $PROCESSES); do
    send_requests_process $process &
done

# Wait for all processes to complete
wait

end_time=$(date +%s.%N)

# Calculate duration
duration=$(echo "$end_time - $start_time" | bc -l)

# Collect results from all processes
total_successful=0
total_failed=0

for process in $(seq 1 $PROCESSES); do
    if [ -f "/tmp/process_${process}_results.txt" ]; then
        line=$(cat "/tmp/process_${process}_results.txt")
        successful=$(echo "$line" | cut -d'|' -f1)
        failed=$(echo "$line" | cut -d'|' -f2)
        total_successful=$((total_successful + successful))
        total_failed=$((total_failed + failed))
    fi
done

# Analyze results
echo ""
echo "📊 Parallel Load Test Results"
echo "============================"

echo "Total requests: $TOTAL_REQUESTS"
echo "Successful: $total_successful"
echo "Failed: $total_failed"

if [ $TOTAL_REQUESTS -gt 0 ]; then
    success_rate=$(echo "scale=2; $total_successful * 100 / $TOTAL_REQUESTS" | bc -l)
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
echo "💡 Parallel Processing Optimizations:"
echo "   • $PROCESSES parallel processes"
echo "   • Reduced curl timeouts for faster requests"
echo "   • Minimal logging for reduced overhead"
echo "   • Keep-alive connections for HTTP requests"
echo "   • Optimized curl settings for maximum speed"

# Check background job status
echo ""
echo "📋 Background Job Status"
echo "======================="
echo "Check job status at: http://localhost:4000/jobs"
echo "Note: Async jobs are processed in the background by Oban workers"

# Cleanup
rm -f "$PAYLOAD_FILE" /tmp/process_*_results.txt

echo ""
echo "Parallel load test completed!" 