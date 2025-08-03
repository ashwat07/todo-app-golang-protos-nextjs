# Todo Monorepo

A monorepo setup with protobuf, Go backend, and Next.js frontend using Nx.

## Structure

```
todo-monorepo/
├── proto/                    # Protocol Buffer definitions
│   └── todo.proto           # Todo service definition
├── libs/
│   ├── go/                  # Generated Go protobuf files
│   └── ts/                  # Generated TypeScript protobuf files (future)
├── apps/
│   ├── todo-web/           # Next.js frontend application
│   └── todo-server/        # Go gRPC server
└── scripts/
    └── generate-proto.sh   # Protobuf generation script
```

## Prerequisites

- Node.js (v18+ recommended)
- Go (v1.19+)
- Protocol Buffers compiler (`protoc`)
- protoc-gen-go and protoc-gen-go-grpc

### Installing protoc

**macOS:**
```bash
brew install protobuf
```

**Ubuntu/Debian:**
```bash
sudo apt update
sudo apt install protobuf-compiler
```

### Installing Go protobuf plugins

```bash
go install google.golang.org/protobuf/cmd/protoc-gen-go@latest
go install google.golang.org/grpc/cmd/protoc-gen-go-grpc@latest
```

Make sure your `$GOPATH/bin` is in your `$PATH`.

## Setup

1. **Install dependencies:**
   ```bash
   npm install
   ```

2. **Generate protobuf files:**
   ```bash
   npm run generate-proto
   ```

3. **Build the Go server dependencies:**
   ```bash
   cd apps/todo-server && go mod tidy
   ```

## Development

### Quick Start

**Option 1: Start both services together (Recommended)**
```bash
npm run dev:all
```
This will automatically:
- Generate protobuf files
- Start the Go server on port 8081
- Start the Next.js frontend on port 4200
- Handle graceful shutdown with Ctrl+C

**Option 2: Start services individually**

1. **Generate protobuf files:**
   ```bash
   npm run generate-proto
   ```

2. **Start the Go server:**
   ```bash
   npm run dev:server
   # or using Nx directly:
   npx nx serve todo-server
   ```
   The gRPC server will start on port 8080, and a REST API will be available at http://localhost:8081

3. **In another terminal, start the Next.js frontend:**
   ```bash
   npm run dev
   # or using Nx directly:
   npx nx serve todo-web
   ```
   The frontend will be available at http://localhost:4200

4. **Test the complete application:**
   - Open http://localhost:4200 in your browser
   - Add, complete, and delete todos
   - All data is stored in-memory on the Go server

### Testing the API

Run the demo script to test all API endpoints:
```bash
npm run demo
```

This will:
- Test all REST API endpoints
- Create sample todos
- Mark todos as done
- Delete todos
- Show the final state

### Manual API Testing

```bash
# Get all todos
curl http://localhost:8081/api/todos

# Add a new todo
curl -X POST http://localhost:8081/api/todos \
  -H "Content-Type: application/json" \
  -d '{"title": "Learn gRPC", "description": "Study Protocol Buffers"}'

# Mark todo as done
curl -X PUT http://localhost:8081/api/todos/[TODO_ID] \
  -H "Content-Type: application/json" \
  -d '{"done": true}'

# Delete a todo
curl -X DELETE http://localhost:8081/api/todos/[TODO_ID]
```

## Nx Integration

### Available Nx Commands

**Project Management:**
- `npx nx show projects` - List all projects
- `npx nx graph` - View project dependency graph
- `npx nx show project todo-server` - Show project details

**Development:**
- `npx nx serve todo-web` - Start Next.js frontend
- `npx nx serve todo-server` - Start Go server
- `npx nx run proto-lib:generate` - Generate protobuf files

**Building:**
- `npx nx build todo-web` - Build Next.js app
- `npx nx build todo-server` - Build Go server binary
- `npx nx run-many --target=build --all` - Build all projects

**Testing:**
- `npx nx test todo-web` - Test Next.js app
- `npx nx run-many --target=test --all` - Test all projects

**Affected Commands:**
- `npx nx affected --target=build` - Build only affected projects
- `npx nx affected --target=test` - Test only affected projects

## Available npm Scripts

- `npm run generate-proto` - Generate protobuf files using Nx
- `npm run dev` - Start the Next.js development server
- `npm run dev:server` - Start the Go gRPC/REST server
- `npm run dev:all` - Start both frontend and backend together
- `npm run build` - Build all applications
- `npm run build:server` - Build the Go server binary
- `npm run build:web` - Build the Next.js application
- `npm run test:all` - Run tests for all applications
- `npm run lint:all` - Run linting for all applications
- `npm run clean` - Clean all build artifacts
- `npm run demo` - Run API demo script
- `npm run graph` - View project dependency graph
- `npm run affected:build` - Build only affected projects
- `npm run affected:test` - Test only affected projects

## API

The Todo service provides the following gRPC endpoints:

- `AddTodo(AddTodoRequest) → AddTodoResponse`
- `GetTodos(GetTodosRequest) → GetTodosResponse`
- `MarkDone(TodoId) → TodoResponse`
- `DeleteTodo(TodoId) → TodoResponse`

## Future Enhancements

- Add TypeScript protobuf generation
- Add gRPC-web client for frontend communication
- Add database persistence
- Add authentication
- Add testing setup
- Add Docker containerization
- Add CI/CD pipeline

## Nx Integration Summary

This monorepo is fully integrated with Nx for efficient development:

✅ **Three Projects Configured:**
- `todo-web` - Next.js frontend application
- `todo-server` - Go gRPC/REST server
- `proto-lib` - Protocol Buffers shared library

✅ **Smart Dependencies:**
- `todo-server` depends on `proto-lib` for protobuf generation
- Nx automatically handles build order and caching
- Only affected projects rebuild when changes are made

✅ **Unified Commands:**
- All projects managed through consistent Nx targets
- `serve`, `build`, `test`, `clean` targets available
- Run individual projects or all projects together

✅ **Development Workflow:**
- `npm run dev:all` - Start both frontend and backend
- `npm run generate-proto` - Generate protobuf files
- `npx nx graph` - Visualize project dependencies
- `npx nx affected --target=build` - Build only changed projects

## Technology Stack

- **Monorepo:** Nx with custom executors
- **Backend:** Go with gRPC and REST API
- **Frontend:** Next.js with TypeScript and Tailwind CSS
- **Protocol:** Protocol Buffers (protobuf)
- **Build System:** Nx + npm scripts + Go modules
- **Development:** Hot reload for both frontend and backend
