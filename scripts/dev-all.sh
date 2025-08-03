#!/bin/bash

# Script to run both frontend and backend simultaneously

set -e

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}🚀 Starting Todo App Development Environment${NC}"
echo -e "${BLUE}=============================================${NC}"
echo ""

# Generate protobuf files first
echo -e "${YELLOW}Generating protobuf files...${NC}"
nx run proto-lib:generate

echo ""
echo -e "${YELLOW}Starting services...${NC}"

# Function to handle cleanup
cleanup() {
    echo ""
    echo -e "${YELLOW}Shutting down services...${NC}"
    kill $SERVER_PID $CLIENT_PID 2>/dev/null || true
    exit 0
}

# Set up signal handlers
trap cleanup SIGINT SIGTERM

# Start the Go server in background
echo -e "${GREEN}Starting Go server...${NC}"
nx serve todo-server &
SERVER_PID=$!

# Wait a moment for server to start
sleep 2

# Start the Next.js client in background
echo -e "${GREEN}Starting Next.js client...${NC}"
nx serve todo-web &
CLIENT_PID=$!

echo ""
echo -e "${GREEN}✅ Both services are running:${NC}"
echo -e "${BLUE}  • Go Server:    http://localhost:8081 (API: /api/todos)${NC}"
echo -e "${BLUE}  • Next.js App:  http://localhost:4200${NC}"
echo ""
echo -e "${YELLOW}Press Ctrl+C to stop both services${NC}"

# Wait for both processes
wait $SERVER_PID $CLIENT_PID
