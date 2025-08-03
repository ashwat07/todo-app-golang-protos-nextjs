module github.com/your-username/todo-monorepo/apps/todo-server

go 1.24.4

replace github.com/your-username/todo-monorepo/libs/go => ../../libs/go

require (
	github.com/your-username/todo-monorepo/libs/go v0.0.0-00010101000000-000000000000
	google.golang.org/grpc v1.74.2
)

require (
	github.com/cenkalti/backoff/v4 v4.1.1 // indirect
	github.com/desertbit/timer v0.0.0-20180107155436-c41aec40b27f // indirect
	github.com/improbable-eng/grpc-web v0.15.0 // indirect
	github.com/klauspost/compress v1.11.7 // indirect
	github.com/rs/cors v1.7.0 // indirect
	golang.org/x/net v0.40.0 // indirect
	golang.org/x/sys v0.33.0 // indirect
	golang.org/x/text v0.25.0 // indirect
	google.golang.org/genproto/googleapis/rpc v0.0.0-20250528174236-200df99c418a // indirect
	google.golang.org/protobuf v1.36.6 // indirect
	nhooyr.io/websocket v1.8.6 // indirect
)
