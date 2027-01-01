<?php

use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\bookController;
use App\Http\Controllers\Api\FavoritesController;
use App\Http\Controllers\Api\ProfileController;
use App\Http\Controllers\Api\categoryController;
use App\Http\Controllers\TelegramWebhookController;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;
use App\Http\Controllers\Api\BorrowOrderController;
use App\Http\Controllers\Api\NotificationController;
use App\Http\Controllers\Api\ReportController;


//signing in & signing up & signing out
//Route::post('/register', [AuthController::class, 'register']);
//Route::post('/login', [AuthController::class, 'login']);
//Route::post('/logout', [AuthController::class, 'logout'])->middleware('auth:sanctum');


//signing in & signing up & signing out & OTP verification via telegram
Route::post('/register',[AuthController::class, 'register']);
Route::post('/verify-register-otp',[AuthController::class,'verifyRegisterOtp']);
Route::post('/login', [AuthController::class, 'login']);
Route::post('/forgot-password',[AuthController::class,'forgotPassword']);
Route::post('/reset-password',[AuthController::class,'resetPassword']);
Route::post('/resend-otp',[AuthController::class,'resendOtp']);

Route::post('/telegram/webhook', [TelegramWebhookController::class, 'handle']);

Route::post('/logout', [AuthController::class, 'logout']) -> middleware('auth:sanctum');

Route::get('/user', function (Request $request) {
    return $request->user();
})->middleware('auth:sanctum');


//showing books and searching for borrower 
Route::get('/books', [bookController::class, 'index']); //sowing books
Route::get('/books/search', [bookController::class, 'search']); //searching a book
Route::get('/details/{id}', [bookController::class, 'showDetails'])->whereNumber('id'); //showing details for a book 
Route::get('/categories', [categoryController::class, 'index']); //showing categories


//showing books and searching and controlling for admin dashboard
Route::middleware(['auth:sanctum', 'is_admin'])->prefix('admin')->group(function () {
    Route::get('/books', [bookController::class, 'adminIndex']); //book list for admin
    Route::get('/books/search', [bookController::class, 'adminSearch']); //search for admin
    Route::post('/books', [bookController::class, 'store']); //adding book for admin
    Route::put('/books/{id}', [bookController::class, 'update']); //editting book for admin
    Route::delete('/books/{id}', [bookController::class, 'destroy']); //deleting book for admin
    Route::post('/add-category', [categoryController::class, 'store']); //adding category
});

Route::middleware('auth:sanctum')->group(function () {
    Route::get('/profileInfo', [ProfileController::class, 'showProfile']);
    Route::put('/profile', [ProfileController::class, 'updateProfile']);

    Route::get('/favorites-list', [FavoritesController::class, 'favoritesList']);
    Route::post('/add-fav/{book}', [FavoritesController::class, 'add2favorite']);
    Route::delete('/remove-fav/{book}', [FavoritesController::class, 'removeFromFavorite']);
});
Route::prefix('orders')->group(function () {
    Route::get('/', [BorrowOrderController::class, 'index']);
    Route::post('/', [BorrowOrderController::class, 'store']);
    Route::get('/archive', [BorrowOrderController::class, 'archive']);
    Route::get('/{id}', [BorrowOrderController::class, 'show'])->whereNumber('id');
    Route::patch('/{id}', [BorrowOrderController::class, 'updateStatus'])->whereNumber('id');
});

Route::middleware('auth:sanctum')->prefix('notifications')->group(function () {
    Route::get('/', [NotificationController::class, 'index']);
    Route::put('/read-all', [NotificationController::class, 'markAllAsRead']);
    Route::put('/{id}/read', [NotificationController::class, 'markAsRead']);
});

Route::middleware('auth:sanctum')->prefix('admin/reports')->group(function () {
    Route::get('/summary', [ReportController::class, 'summary']);
    Route::get('/top-books', [ReportController::class, 'topBooks']);
});
