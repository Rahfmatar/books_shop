<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Book extends Model
{
    public $timestamps = false;

    protected $fillable = [
        'category_id',
        'title',
        'author',
        'description',
        'pride',
        'stock_quantity',
    ];

    public function category(){
        return $this->belongsTo(Category::class);
    }
}
