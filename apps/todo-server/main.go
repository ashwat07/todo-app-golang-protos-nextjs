package main

import (
	"context"
	"encoding/json"
	"fmt"
	"log"
	"net"
	"net/http"
	"time"

	"github.com/your-username/todo-monorepo/libs/go/github.com/your-username/todo-monorepo/libs/go/proto"
	"google.golang.org/grpc"
	"google.golang.org/grpc/reflection"
	"github.com/improbable-eng/grpc-web/go/grpcweb"
)

// TodoServer implements the TodoService
type TodoServer struct {
	proto.UnimplementedTodoServiceServer
	todos map[string]*proto.Todo
}

// NewTodoServer creates a new instance of TodoServer
func NewTodoServer() *TodoServer {
	return &TodoServer{
		todos: make(map[string]*proto.Todo),
	}
}

// AddTodo implements the AddTodo RPC
func (s *TodoServer) AddTodo(ctx context.Context, req *proto.AddTodoRequest) (*proto.AddTodoResponse, error) {
	id := fmt.Sprintf("todo_%d", time.Now().UnixNano())
	now := time.Now().Unix()
	
	todo := &proto.Todo{
		Id:          id,
		Title:       req.Title,
		Description: req.Description,
		Done:        false,
		CreatedAt:   now,
		UpdatedAt:   now,
	}
	
	s.todos[id] = todo
	
	return &proto.AddTodoResponse{
		Todo: todo,
	}, nil
}

// GetTodos implements the GetTodos RPC
func (s *TodoServer) GetTodos(ctx context.Context, req *proto.GetTodosRequest) (*proto.GetTodosResponse, error) {
	var todos []*proto.Todo
	for _, todo := range s.todos {
		todos = append(todos, todo)
	}
	
	return &proto.GetTodosResponse{
		Todos: todos,
	}, nil
}

// MarkDone implements the MarkDone RPC
func (s *TodoServer) MarkDone(ctx context.Context, req *proto.TodoId) (*proto.TodoResponse, error) {
	todo, exists := s.todos[req.Id]
	if !exists {
		return &proto.TodoResponse{
			Success: false,
			Message: "Todo not found",
		}, nil
	}
	
	todo.Done = true
	todo.UpdatedAt = time.Now().Unix()
	
	return &proto.TodoResponse{
		Todo:    todo,
		Success: true,
		Message: "Todo marked as done",
	}, nil
}

// DeleteTodo implements the DeleteTodo RPC
func (s *TodoServer) DeleteTodo(ctx context.Context, req *proto.TodoId) (*proto.TodoResponse, error) {
	todo, exists := s.todos[req.Id]
	fmt.Println("Deleting todo with ID:", req.Id)
	if !exists {
		return &proto.TodoResponse{
			Success: false,
			Message: "Todo not found",
		}, nil
	}
	
	delete(s.todos, req.Id)
	
	return &proto.TodoResponse{
		Todo:    todo,
		Success: true,
		Message: "Todo deleted",
	}, nil
}

// REST API structures
type CreateTodoRequest struct {
	Title       string `json:"title"`
	Description string `json:"description"`
}

type UpdateTodoRequest struct {
	Done bool `json:"done"`
}

// REST API handlers
func handleTodos(w http.ResponseWriter, r *http.Request, server *TodoServer) {
	w.Header().Set("Content-Type", "application/json")
	
	switch r.Method {
	case "GET":
		resp, err := server.GetTodos(context.Background(), &proto.GetTodosRequest{})
		if err != nil {
			http.Error(w, err.Error(), http.StatusInternalServerError)
			return
		}
		json.NewEncoder(w).Encode(resp.Todos)
		
	case "POST":
		var req CreateTodoRequest
		if err := json.NewDecoder(r.Body).Decode(&req); err != nil {
			http.Error(w, "Invalid JSON", http.StatusBadRequest)
			return
		}
		
		resp, err := server.AddTodo(context.Background(), &proto.AddTodoRequest{
			Title:       req.Title,
			Description: req.Description,
		})
		if err != nil {
			http.Error(w, err.Error(), http.StatusInternalServerError)
			return
		}
		w.WriteHeader(http.StatusCreated)
		json.NewEncoder(w).Encode(resp.Todo)
		
	default:
		http.Error(w, "Method not allowed", http.StatusMethodNotAllowed)
	}
}

func handleTodoByID(w http.ResponseWriter, r *http.Request, server *TodoServer) {
	w.Header().Set("Content-Type", "application/json")
	
	id := r.URL.Path[11:] // Remove "/api/todos/" prefix
	
	switch r.Method {
	case "PUT":
		var req UpdateTodoRequest
		if err := json.NewDecoder(r.Body).Decode(&req); err != nil {
			http.Error(w, "Invalid JSON", http.StatusBadRequest)
			return
		}
		
		if req.Done {
			resp, err := server.MarkDone(context.Background(), &proto.TodoId{Id: id})
			if err != nil {
				http.Error(w, err.Error(), http.StatusInternalServerError)
				return
			}
			if !resp.Success {
				http.Error(w, resp.Message, http.StatusNotFound)
				return
			}
			json.NewEncoder(w).Encode(resp.Todo)
		} else {
			http.Error(w, "Only marking as done is supported", http.StatusBadRequest)
		}
		
	case "DELETE":
		resp, err := server.DeleteTodo(context.Background(), &proto.TodoId{Id: id})
		if err != nil {
			http.Error(w, err.Error(), http.StatusInternalServerError)
			return
		}
		if !resp.Success {
			http.Error(w, resp.Message, http.StatusNotFound)
			return
		}
		w.WriteHeader(http.StatusNoContent)
		
	default:
		http.Error(w, "Method not allowed", http.StatusMethodNotAllowed)
	}
}

func main() {
	// Create gRPC server
	lis, err := net.Listen("tcp", ":8080")
	if err != nil {
		log.Fatalf("Failed to listen: %v", err)
	}

	s := grpc.NewServer()
	todoServer := NewTodoServer()
	
	proto.RegisterTodoServiceServer(s, todoServer)
	reflection.Register(s)

	// Create gRPC-Web server
	grpcWebServer := grpcweb.WrapServer(s)
	go func() {
		// Create separate multiplexer for gRPC-Web server
		grpcWebMux := http.NewServeMux()
		grpcWebMux.HandleFunc("/", func(w http.ResponseWriter, r *http.Request) {
			// Enable CORS for gRPC-Web
			w.Header().Set("Access-Control-Allow-Origin", "*")
			w.Header().Set("Access-Control-Allow-Methods", "POST, GET, OPTIONS, PUT, DELETE")
			w.Header().Set("Access-Control-Allow-Headers", "Accept, Content-Type, Content-Length, Accept-Encoding, X-CSRF-Token, Authorization, X-User-Agent, X-Grpc-Web")
			w.Header().Set("Access-Control-Expose-Headers", "Grpc-Status, Grpc-Message")
			
			if r.Method == "OPTIONS" {
				w.WriteHeader(http.StatusOK)
				return
			}
			
			grpcWebServer.ServeHTTP(w, r)
		})
		
		log.Println("gRPC-Web server starting on port 8082")
		if err := http.ListenAndServe(":8082", grpcWebMux); err != nil {
			log.Printf("gRPC-Web server error: %v", err)
		}
	}()

	// Create HTTP server for REST API and health check
	go func() {
		// Create separate multiplexer for REST API server
		restMux := http.NewServeMux()
		restMux.HandleFunc("/", func(w http.ResponseWriter, r *http.Request) {
			w.Header().Set("Access-Control-Allow-Origin", "*")
			w.Header().Set("Access-Control-Allow-Methods", "GET, POST, PUT, DELETE, OPTIONS")
			w.Header().Set("Access-Control-Allow-Headers", "Content-Type")
			
			if r.Method == "OPTIONS" {
				w.WriteHeader(http.StatusOK)
				return
			}
			
			switch r.URL.Path {
			case "/health":
				w.WriteHeader(http.StatusOK)
				fmt.Fprintf(w, "OK")
			case "/api/todos":
				handleTodos(w, r, todoServer)
			default:
				if len(r.URL.Path) > 11 && r.URL.Path[:11] == "/api/todos/" {
					handleTodoByID(w, r, todoServer)
				} else {
					http.NotFound(w, r)
				}
			}
		})
		
		log.Println("HTTP server starting on port 8081")
		if err := http.ListenAndServe(":8081", restMux); err != nil {
			log.Printf("HTTP server error: %v", err)
		}
	}()

	log.Println("gRPC server starting on port 8080")
	if err := s.Serve(lis); err != nil {
		log.Fatalf("Failed to serve: %v", err)
	}
}
