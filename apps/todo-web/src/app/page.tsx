'use client';

import { useState, useEffect } from 'react';
import { TodoServiceClient, Todo } from '../../../../libs/ts/todo-client';

// Initialize REST API client
const apiClient = new TodoServiceClient('http://localhost:8081');

export default function TodoApp() {
  const [todos, setTodos] = useState<Todo[]>([]);
  const [newTodo, setNewTodo] = useState({ title: '', description: '' });
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState<string | null>(null);

  // Fetch todos using REST API client
  const fetchTodos = async () => {
    try {
      setLoading(true);
      const todos = await apiClient.getTodos();
      setTodos(todos);
      setError(null);
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Failed to fetch todos via API');
    } finally {
      setLoading(false);
    }
  };

  // Add a new todo using REST API client
  const addTodo = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!newTodo.title.trim()) return;

    try {
      setLoading(true);
      const createdTodo = await apiClient.addTodo({
        title: newTodo.title,
        description: newTodo.description,
      });
      
      // Add to local state for immediate UI update
      setTodos(prevTodos => [...prevTodos, createdTodo]);
      setNewTodo({ title: '', description: '' });
      setError(null);
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Failed to add todo via API');
    } finally {
      setLoading(false);
    }
  };

  // Mark todo as done using REST API client
  const markTodoDone = async (id: string) => {
    try {
      const updatedTodo = await apiClient.markTodoDone(id);
      
      // Update local state for immediate UI update
      setTodos(prevTodos => 
        prevTodos.map(todo => 
          todo.id === id ? updatedTodo : todo
        )
      );
      setError(null);
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Failed to mark todo as done via API');
    }
  };

  // Delete todo using REST API client
  const deleteTodo = async (id: string) => {
    try {
      await apiClient.deleteTodo(id);
      
      // Remove from local state for immediate UI update
      setTodos(prevTodos => prevTodos.filter(todo => todo.id !== id));
      setError(null);
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Failed to delete todo via API');
    }
  };

  // Load todos on component mount
  useEffect(() => {
    fetchTodos();
  }, []);

  return (
    <div className="min-h-screen bg-gray-50 py-8">
      <div className="max-w-4xl mx-auto px-4">
        <div className="bg-white rounded-lg shadow-md p-6">
          <h1 className="text-3xl font-bold text-gray-900 mb-8 text-center">
            📝 Todo App
          </h1>
          
          {error && (
            <div className="bg-red-100 border border-red-400 text-red-700 px-4 py-3 rounded mb-6">
              {error}
            </div>
          )}

          {/* Add Todo Form */}
          <form onSubmit={addTodo} className="mb-8">
            <div className="grid grid-cols-1 md:grid-cols-2 gap-4 mb-4">
              <input
                type="text"
                placeholder="Todo title"
                value={newTodo.title}
                onChange={(e) => setNewTodo({ ...newTodo, title: e.target.value })}
                className="border border-gray-300 rounded-lg px-4 py-2 focus:outline-none focus:ring-2 focus:ring-blue-500"
                disabled={loading}
              />
              <input
                type="text"
                placeholder="Description (optional)"
                value={newTodo.description}
                onChange={(e) => setNewTodo({ ...newTodo, description: e.target.value })}
                className="border border-gray-300 rounded-lg px-4 py-2 focus:outline-none focus:ring-2 focus:ring-blue-500"
                disabled={loading}
              />
            </div>
            <button
              type="submit"
              disabled={loading || !newTodo.title.trim()}
              className="w-full md:w-auto bg-blue-500 hover:bg-blue-600 disabled:bg-gray-300 text-white px-6 py-2 rounded-lg transition-colors"
            >
              {loading ? 'Adding...' : 'Add Todo'}
            </button>
          </form>

          {/* Todos List */}
          {loading && todos.length === 0 ? (
            <div className="text-center py-8">
              <div className="animate-spin rounded-full h-12 w-12 border-b-2 border-blue-500 mx-auto"></div>
              <p className="mt-4 text-gray-600">Loading todos...</p>
            </div>
          ) : todos.length === 0 ? (
            <div className="text-center py-8">
              <p className="text-gray-600 text-lg">No todos yet. Add one above!</p>
            </div>
          ) : (
            <div className="space-y-4">
              <h2 className="text-xl font-semibold text-gray-800 mb-4">
                Your Todos ({todos.length})
              </h2>
              {todos.map((todo) => (
                <div
                  key={todo.id}
                  className={`border rounded-lg p-4 ${
                    todo.done
                      ? 'bg-gray-50 border-gray-200'
                      : 'bg-white border-gray-300'
                  }`}
                >
                  <div className="flex justify-between items-start">
                    <div className="flex-1">
                      <h3
                        className={`text-lg font-medium ${
                          todo.done
                            ? 'text-gray-500 line-through'
                            : 'text-gray-900'
                        }`}
                      >
                        {todo.title}
                      </h3>
                      {todo.description && (
                        <p
                          className={`text-sm mt-1 ${
                            todo.done ? 'text-gray-400' : 'text-gray-600'
                          }`}
                        >
                          {todo.description}
                        </p>
                      )}
                      <p className="text-xs text-gray-400 mt-2">
                        Created: {new Date(todo.created_at * 1000).toLocaleString()}
                      </p>
                    </div>
                    <div className="flex space-x-2 ml-4">
                      {!todo.done && (
                        <button
                          onClick={() => markTodoDone(todo.id)}
                          className="bg-green-500 hover:bg-green-600 text-white px-3 py-1 rounded text-sm transition-colors"
                        >
                          ✓ Done
                        </button>
                      )}
                      <button
                        onClick={() => deleteTodo(todo.id)}
                        className="bg-red-500 hover:bg-red-600 text-white px-3 py-1 rounded text-sm transition-colors"
                      >
                        🗑 Delete
                      </button>
                    </div>
                  </div>
                </div>
              ))}
            </div>
          )}
        </div>

        {/* Footer */}
        <footer className="text-center mt-8">
          <p className="text-gray-600">
            Built with{' '}
            <span className="font-semibold">Next.js</span> +{' '}
            <span className="font-semibold">Go gRPC</span> +{' '}
            <span className="font-semibold">Protocol Buffers</span>
          </p>
        </footer>
      </div>
    </div>
  );
}
