<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use Illuminate\Validation\Rule;

class ProfileController extends Controller
{
    public function showProfile(Request $request)
    {
        $user = $request->user();

        return response()->json([
            'status' => true,
            'data' => [
                'name' => $user->name,
                'phone' => $user->phone,
                'location' => $user->location,
                'payment info' => $user->payment_info,
                'created at' => $user->created_at,
            ]
        ], 200);
    }

    public function updateProfile(Request $request)
    {
        $user = $request->user();

        $validated = $request->validate([
            'name' => ['sometimes', 'required', 'string', 'max:255'],
            'phone' => [
                'sometimes',
                'required',
                'string',
                'max:20',
                Rule::unique('users', 'phone')->ignore($user->id),
            ]
        ]);

        $user->fill($validated);
        $user->save();

        return response()->json([
            'status' => true,
            'message' => 'profile updated successfully',
            'data' => [
                'name' => $user->name,
                'phone' => $user->phone,
                'location' => $user->location,
                'payment info' => $user->payment_info,
                'created at' => $user->created_at,
            ]
        ], 200);
    }
}
