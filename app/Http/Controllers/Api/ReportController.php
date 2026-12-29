<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Book;
use App\Models\Order;
use Illuminate\Support\Facades\DB;

class ReportController extends Controller
{
    public function summary()
    {
        $ordersByStatus = Order::select('status', DB::raw('COUNT(*) as total'))
            ->groupBy('status')
            ->pluck('total', 'status');

        return response()->json([
            'total_books' => Book::count(),
            'total_orders' => Order::count(),
            'orders_by_status' => $ordersByStatus,
        ]);
    }

    public function topBooks()
    {
        $topBooks = DB::table('order_items')
            ->join('books', 'order_items.book_id', '=', 'books.id')
            ->select(
                'books.id',
                'books.title',
                DB::raw('SUM(order_items.quantity) as total_ordered_quantity'),
                DB::raw('COUNT(DISTINCT order_items.order_id) as orders_count')
            )
            ->groupBy('books.id', 'books.title')
            ->orderByDesc('total_ordered_quantity')
            ->limit(10)
            ->get();

        return response()->json([
            'data' => $topBooks,
        ]);
    }
}