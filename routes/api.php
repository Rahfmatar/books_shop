<?php

use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;
use App\Http\Controllers\Api\BorrowOrderController;

Route::get('/user', function (Request $request) {
    return $request->user();
})->middleware('auth:sanctum');


Route::prefix('orders')->group(function () {
    Route::get('/', [BorrowOrderController::class, 'index']);
    Route::post('/', [BorrowOrderController::class, 'store']);
    Route::get('/archive', [BorrowOrderController::class, 'archive']);
    Route::get('/{id}', [BorrowOrderController::class, 'show'])->whereNumber('id');
});