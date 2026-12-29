<?php

use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;
use App\Http\Controllers\Api\BorrowOrderController;
use App\Http\Controllers\Api\NotificationController;
use App\Http\Controllers\Api\ReportController;

Route::get('/user', function (Request $request) {
    return $request->user();
})->middleware('auth:sanctum');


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