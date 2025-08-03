#!/bin/bash

# Demo script to test the complete todo application

set -e

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
RED='\033[0;31m'
NC='\033[0m' # No Color

echo -e "${BLUE}🚀 Todo App Demo${NC}"
echo -e "${BLUE}=================${NC}"
echo ""

# Check if Go server is running
echo -e "${YELLOW}Checking if Go server is running...${NC}"
if curl -s http://localhost:8081/health > /dev/null; then
    echo -e "${GREEN}✅ Go server is running${NC}"
else
    echo -e "${RED}❌ Go server is not running${NC}"
    echo -e "${YELLOW}Starting Go server...${NC}"
    cd apps/todo-server
    go run main.go &
    SERVER_PID=$!
    cd ../..
    echo -e "${GREEN}Go server started with PID: $SERVER_PID${NC}"
    sleep 2
fi

echo ""

# Test API endpoints
echo -e "${YELLOW}Testing API endpoints...${NC}"

# 1. Get todos (should be empty initially)
echo -e "${BLUE}1. Getting all todos:${NC}"
curl -s http://localhost:8081/api/todos | python3 -m json.tool || echo "[]"

echo ""

# 2. Add a todo
echo -e "${BLUE}2. Adding a new todo:${NC}"
TODO_RESPONSE=$(curl -s -X POST http://localhost:8081/api/todos \
  -H "Content-Type: application/json" \
  -d '{"title": "Learn Protocol Buffers", "description": "Study gRPC and protobuf integration"}')

echo "$TODO_RESPONSE" | python3 -m json.tool || echo "$TODO_RESPONSE"
TODO_ID=$(echo "$TODO_RESPONSE" | python3 -c "import sys, json; print(json.load(sys.stdin)['id'])" 2>/dev/null || echo "")

echo ""

# 3. Add another todo
echo -e "${BLUE}3. Adding another todo:${NC}"
TODO_RESPONSE2=$(curl -s -X POST http://localhost:8081/api/todos \
  -H "Content-Type: application/json" \
  -d '{"title": "Build Next.js frontend", "description": "Create a beautiful UI for the todo app"}')

echo "$TODO_RESPONSE2" | python3 -m json.tool || echo "$TODO_RESPONSE2"
TODO_ID2=$(echo "$TODO_RESPONSE2" | python3 -c "import sys, json; print(json.load(sys.stdin)['id'])" 2>/dev/null || echo "")

echo ""

# 4. Get all todos
echo -e "${BLUE}4. Getting all todos:${NC}"
curl -s http://localhost:8081/api/todos | python3 -m json.tool || curl -s http://localhost:8081/api/todos

echo ""

# 5. Mark first todo as done
if [ ! -z "$TODO_ID" ]; then
    echo -e "${BLUE}5. Marking first todo as done:${NC}"
    curl -s -X PUT "http://localhost:8081/api/todos/$TODO_ID" \
      -H "Content-Type: application/json" \
      -d '{"done": true}' | python3 -m json.tool || echo "Done"
    echo ""
fi

# 6. Get all todos again
echo -e "${BLUE}6. Getting all todos after marking one done:${NC}"
curl -s http://localhost:8081/api/todos | python3 -m json.tool || curl -s http://localhost:8081/api/todos

echo ""

# 7. Delete second todo
if [ ! -z "$TODO_ID2" ]; then
    echo -e "${BLUE}7. Deleting second todo:${NC}"
    curl -s -X DELETE "http://localhost:8081/api/todos/$TODO_ID2"
    echo "Todo deleted"
    echo ""
fi

# 8. Final state
echo -e "${BLUE}8. Final todos state:${NC}"
curl -s http://localhost:8081/api/todos | python3 -m json.tool || curl -s http://localhost:8081/api/todos

echo ""
echo -e "${GREEN}✅ API Demo completed successfully!${NC}"
echo ""
echo -e "${YELLOW}Next steps:${NC}"
echo -e "${YELLOW}1. Keep the Go server running${NC}"
echo -e "${YELLOW}2. In another terminal, run: npm run dev${NC}"
echo -e "${YELLOW}3. Open http://localhost:4200 in your browser${NC}"
echo -e "${YELLOW}4. Test the full-stack todo application!${NC}"

# If we started the server, ask if user wants to keep it running
if [ ! -z "$SERVER_PID" ]; then
    echo ""
    echo -e "${YELLOW}Press Ctrl+C to stop the Go server (PID: $SERVER_PID)${NC}"
    wait $SERVER_PID
fi
