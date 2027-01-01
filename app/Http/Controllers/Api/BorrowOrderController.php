<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Book;
use App\Models\Order;
use App\Models\OrderItem;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class BorrowOrderController extends Controller
{
    public function store(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'user_id' => ['required', 'integer'],
            'delivery_location' => ['nullable', 'string', 'max:255'],
            'payment_details' => ['nullable', 'string', 'max:255'],
            'items' => ['required', 'array', 'min:1'],
            'items.*.book_id' => ['required', 'integer', 'exists:books,id'],
            'items.*.quantity' => ['required', 'integer', 'min:1'],
            'items.*.return_date' => ['nullable', 'integer'],
        ]);

        try {
            $order = DB::transaction(function () use ($validated) {
                $order = Order::create([
                    'user_id' => $validated['user_id'],
                    'status' => 'pending',
                    'payment_status' => 'unpaid',
                    'delivery_location' => $validated['delivery_location'] ?? null,
                    'payment_details' => $validated['payment_details'] ?? null,
                    'created_at' => now(),
                ]);

                foreach ($validated['items'] as $item) {
                    $book = Book::lockForUpdate()->findOrFail($item['book_id']);

                    if ($book->stock_quantity < $item['quantity']) {
                        abort(422, "Insufficient stock for book ID {$book->id}.");
                    }

                    $book->decrement('stock_quantity', $item['quantity']);

                    OrderItem::create([
                        'order_id' => $order->id,
                        'book_id' => $book->id,
                        'quantity' => $item['quantity'],
                        'return_date' => $item['return_date'] ?? null,
                    ]);
                }

                return $order->load('orderItems.book');
            });

            return response()->json([
                'message' => 'Borrow order created successfully.',
                'data' => $order,
            ], 201);
        } catch (\Throwable $e) {
            $status = method_exists($e, 'getStatusCode') ? $e->getStatusCode() : 500;

            return response()->json([
                'message' => $e->getMessage() ?: 'Failed to create borrow order.',
            ], $status >= 400 && $status < 600 ? $status : 500);
        }
    }

    public function index(Request $request): JsonResponse
    {
        $query = Order::with('orderItems.book')->orderByDesc('id');

        if ($request->filled('user_id')) {
            $query->where('user_id', (int) $request->query('user_id'));
        }

        return response()->json([
            'data' => $query->get(),
        ]);
    }

    public function show(int $id): JsonResponse
    {
        $order = Order::with('orderItems.book')->findOrFail($id);

        return response()->json([
            'data' => $order,
        ]);
    }

    public function archive(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'user_id' => ['required', 'integer'],
        ]);

        $orders = Order::with('orderItems.book')
            ->where('user_id', (int) $validated['user_id'])
            ->orderByDesc('created_at')
            ->get();

        return response()->json([
            'data' => $orders,
        ]);
    }

    public function updateStatus(Request $request, int $id): JsonResponse
{
    $validated = $request->validate([
        'status' => ['required', 'string', 'in:pending,preparing,shipped,received,cancelled'],
    ]);

    $order = Order::findOrFail($id);
    $order->update([
        'status' => $validated['status'],
    ]);

    return response()->json([
        'message' => 'Order status updated successfully.',
        'data' => $order->load('orderItems.book'),
    ]);
}

}
