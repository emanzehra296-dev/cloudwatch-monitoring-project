#!/bin/bash

# stress-test.sh
# Purpose: Simulate high CPU load on EC2 instance to trigger CloudWatch Alarms
# Usage: ./stress-test.sh [duration_in_seconds]

DURATION=${1:-120}   # default 120 seconds (2 minutes) agar kuch na diya jaye

echo "Installing 'stress' tool (if not already installed)..."
sudo yum install -y stress 2>/dev/null || sudo apt-get install -y stress 2>/dev/null

echo "Starting CPU stress test for $DURATION seconds..."
echo "Open CloudWatch console to watch CPUUtilization metric rise."

stress --cpu 2 --timeout "$DURATION"

echo "Stress test complete. CPU load should return to normal shortly."