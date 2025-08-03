// Shared TypeScript types matching Go server JSON response
// These match the actual JSON field names from the Go server!
export interface Todo {
  id: string;
  title: string;
  description: string;
  done: boolean;
  created_at: number; // Unix timestamp (snake_case to match Go JSON tags)
  updated_at: number; // Unix timestamp (snake_case to match Go JSON tags)
}

export interface AddTodoRequest {
  title: string;
  description: string;
}

export interface AddTodoResponse {
  todo: Todo;
}

export interface GetTodosRequest {
  // Empty for now - could add filters later
}

export interface GetTodosResponse {
  todos: Todo[];
}

export interface TodoId {
  id: string;
}

export interface TodoResponse {
  todo: Todo;
  success: boolean;
  message: string;
}

// REST API client class
export class TodoServiceClient {
  private hostname: string;

  constructor(hostname: string) {
    this.hostname = hostname;
  }

  async addTodo(request: AddTodoRequest): Promise<Todo> {
    const response = await fetch(`${this.hostname}/api/todos`, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
      },
      body: JSON.stringify(request),
    });

    if (!response.ok) {
      throw new Error(`API call failed: ${response.status}`);
    }

    const todo: Todo = await response.json();
    return todo;
  }

  async getTodos(): Promise<Todo[]> {
    const response = await fetch(`${this.hostname}/api/todos`, {
      method: 'GET',
      headers: {
        'Content-Type': 'application/json',
      },
    });

    if (!response.ok) {
      throw new Error(`API call failed: ${response.status}`);
    }

    const todos: Todo[] = await response.json();
    return todos || [];
  }

  async markTodoDone(id: string): Promise<Todo> {
    const response = await fetch(`${this.hostname}/api/todos/${id}`, {
      method: 'PUT',
      headers: {
        'Content-Type': 'application/json',
      },
      body: JSON.stringify({ done: true }),
    });

    if (!response.ok) {
      throw new Error(`API call failed: ${response.status}`);
    }

    const todo: Todo = await response.json();
    return todo;
  }

  async deleteTodo(id: string): Promise<void> {
    const response = await fetch(`${this.hostname}/api/todos/${id}`, {
      method: 'DELETE',
      headers: {
        'Content-Type': 'application/json',
      },
    });

    if (!response.ok) {
      throw new Error(`API call failed: ${response.status}`);
    }
    // Delete operations return 204 No Content
  }
}
