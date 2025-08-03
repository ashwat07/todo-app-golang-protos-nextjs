#!/bin/bash

# Script to demonstrate Nx integration

set -e

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
RED='\033[0;31m'
NC='\033[0m' # No Color

echo -e "${BLUE}🚀 Nx Todo Monorepo Demo${NC}"
echo -e "${BLUE}=========================${NC}"
echo ""

echo -e "${YELLOW}1. Showing all projects in the workspace:${NC}"
npx nx show projects
echo ""

echo -e "${YELLOW}2. Generating protobuf files using Nx:${NC}"
npx nx run proto-lib:generate
echo ""

echo -e "${YELLOW}3. Building the Go server using Nx:${NC}"
npx nx build todo-server
echo ""

echo -e "${YELLOW}4. Cleaning Go server build:${NC}"
npx nx run todo-server:clean
echo ""

echo -e "${YELLOW}5. Running Go mod tidy using Nx:${NC}"
npx nx run todo-server:tidy
echo ""

echo -e "${YELLOW}6. Testing dependency management:${NC}"
echo "  Dependencies for todo-server:"
npx nx show project todo-server --json | grep -E '"dependencies|implicitDependencies"' || echo "  No dependencies configured"
echo ""

echo -e "${GREEN}✅ Nx integration demo completed!${NC}"
echo ""
echo -e "${YELLOW}Available Nx commands:${NC}"
echo -e "${BLUE}  • npx nx serve todo-server    ${NC}# Start Go server"
echo -e "${BLUE}  • npx nx serve todo-web       ${NC}# Start Next.js app"
echo -e "${BLUE}  • npx nx build todo-server    ${NC}# Build Go binary"
echo -e "${BLUE}  • npx nx run-many --target=build --all  ${NC}# Build all projects"
echo -e "${BLUE}  • npx nx graph                ${NC}# View dependency graph"
echo -e "${BLUE}  • npx nx affected --target=build        ${NC}# Build affected projects"
echo ""
echo -e "${YELLOW}Development shortcuts:${NC}"
echo -e "${BLUE}  • npm run dev:all             ${NC}# Start both frontend & backend"
echo -e "${BLUE}  • npm run generate-proto      ${NC}# Generate protobuf files"
echo -e "${BLUE}  • npm run build               ${NC}# Build all projects"
