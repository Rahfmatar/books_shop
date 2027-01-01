<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use App\Models\Book;
use App\Models\Category;



class bookController extends Controller
{
    //display books list with categories for the borrower(except book with quantity 0)
    public function index(Request $request)
    {
        $query = Book::with('category')
            ->where('stock_quantity', '>', 0);

        if ($request->filled('category_id')) {
            $query->where('category_id', $request->category_id);
        }

        return response()->json($query->get(), 200);
    }

    //display ALL books list with categories and IDs for the admin
    public function adminIndex()
    {
        $books = Book::with('category')->get();
        return response()->json($books, 200);
    }

    //adding book (for admin dashboard)
    public function store(Request $request)
    {
        $validated = $request->validate([
            'category_id' => ['required', 'integer', 'exists:categories,id'],
            'title' => ['required', 'string', 'max:255'],
            'author' => ['required', 'string', 'max:255'],
            'description' => ['nullable', 'string'],
            'price' => ['required', 'numeric', 'min:0'],
            'stock_quantity' => ['required', 'integer', 'min:0']
        ]);

        $book = Book::create($validated);

        return response()->json([
            'message' => 'book added successfully',
            'book' => $book->load('category')
        ], 201);
    }

    //deleting a book (for admin dashboard) 
    public function destroy($id)
    {
        $book = Book::find($id);

        if (!$book) {
            return response([
                'message' => 'the book is not found'
            ], 404);
        }

        try {
            $book->delete();
            return response()->json([
                'message' => 'the book has been deleted successfully'
            ], 200);
        } catch (\Illuminate\Database\QueryException $e) {
            return response()->json([
                'message' => "you can't delete this book because it's connected to an order or any other register",
            ], 409);
        }
    }

    //editting a book information
    public function update(Request $request, $id)
    {
        $book = Book::find($id);

        if (!$book) {
            return response()->json([
                'message' => 'the book not found',
            ], 404);
        }

        $validated = $request->validate([
            'category_id' => ['sometimes', 'required', 'integer', 'exists:categories,id'],
            'title' => ['sometimes', 'required', 'string', 'max:255'],
            'author' => ['sometimes', 'required', 'string', 'max:255'],
            'description' => ['nullable', 'string'],
            'price' => ['sometimes', 'required', 'numeric', 'min:0'],
            'stock_quantity' => ['sometimes', 'required', 'integer', 'min:0'],
        ]);

        $book->update($validated);

        return response()->json([
            'message' => 'book editted successfully',
            'book' => $book->load('category')
        ], 200);
    }

    //searching for books or categories for borrower
    public function search(Request $request)
    {

        $query = Book::with('category')
            ->where('stock_quantity', '>', 0);

        if ($request->filled('title')) {
            $query->where('title', 'like', '%' . $request->title . '%');
        }

        if ($request->filled('category_name')) {
            $categoryIds = category::where('name', 'like', '%' . $request->category_name . '%')
                ->pluck('id');

            $query->whereIn('category_id', $categoryIds);
        }

        return response()->json($query->get());
    }


    public function adminSearch(Request $request)
    {
        $query = Book::with('category');

        if ($request->filled('title')) {
            $query->where('title', 'like', '%' . $request->title . '%');
        }

        if ($request->filled('category_name')) {
            $categoryIds = Category::where('name', 'like', '%' . $request->category_name . '%')
                ->pluck('id');

            $query->whereIn('category_id', $categoryIds);
        }

        return response()->json($query->get());
    }

    public function showDetails($id)
    {
        $book = Book::with('category')->find($id);

        if (!$book) {
            return response()->json([
                'status' => false,
                'message' => 'the book is not found',
            ], 404);
        }

        return response()->json([
            'status' => true,
            'data' => [
                'title' => $book->title,
                'category' => $book->category?->name ?? $book->category,
                'description' => $book->description,
                'author' => $book->author,
                'price' => $book->price,
                'quantity' => $book->stock_quantity,
            ],
        ], 200);
    }
}
