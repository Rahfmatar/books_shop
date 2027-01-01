<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Book;
use App\Models\User;
use Illuminate\Http\Request;

class FavoritesController extends Controller
{
    public function favoritesList(Request $request)
    {
        $books = $request->user()
            ->favoriteBooks()
            ->orderBydesc('favorites.id')
            ->paginate(15);

        return response()->json([
            'favorites' => $books
        ], 200);
    }

    public function add2favorite(Request $request, Book $book)
    {
        $user = $request->user();

        if ($user->favoriteBooks()->where('book_id', $book->id)->exists()) {
            return response()->json([
                'message' => 'book is already in the favorite list.'
            ], 409);
        }

        $user->favoriteBooks()->attach($book->id);

        return response()->json([
            'message' => 'book added to the favorite list'
        ], 201);
    }

    public function removeFromFavorite(Request $request, Book $book)
    {
        $user = $request->user();
        $detached = $user->favoriteBooks()->detach($book->id);

        if ($detached === 0) {
            return response()->json([
                'message' => 'book is not in the favorites list'
            ], 404);
        }

        return response()->json([
            'message' => 'book removed from the favorites list'
        ], 200);
    }
}
