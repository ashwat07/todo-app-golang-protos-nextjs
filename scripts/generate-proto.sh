#!/bin/bash

# Script to generate protobuf files for Go and TypeScript

set -e

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${YELLOW}Generating protobuf files...${NC}"

# Create output directories
mkdir -p libs/go/proto
mkdir -p libs/ts/proto

# Generate Go files
echo -e "${GREEN}Generating Go protobuf files...${NC}"
protoc --go_out=libs/go --go-grpc_out=libs/go --proto_path=proto proto/todo.proto

# Generate TypeScript files for gRPC-Web
echo -e "${GREEN}Generating TypeScript gRPC-Web files...${NC}"
if command -v protoc-gen-grpc-web &> /dev/null; then
    # Generate gRPC-Web TypeScript files
    protoc --js_out=import_style=commonjs:libs/ts --grpc-web_out=import_style=typescript,mode=grpcwebtext:libs/ts --proto_path=proto proto/todo.proto
else
    echo -e "${YELLOW}protoc-gen-grpc-web not installed. Installing...${NC}"
    # Try to install protoc-gen-grpc-web if not available
    if command -v npm &> /dev/null; then
        npm install -g protoc-gen-grpc-web
        protoc --js_out=import_style=commonjs:libs/ts --grpc-web_out=import_style=typescript,mode=grpcwebtext:libs/ts --proto_path=proto proto/todo.proto
    else
        echo -e "${YELLOW}Please install protoc-gen-grpc-web manually${NC}"
    fi
fi

echo -e "${GREEN}Protobuf generation complete!${NC}"
