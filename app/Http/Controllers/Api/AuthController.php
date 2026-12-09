<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use App\Models\User;
use Illuminate\Support\Facades\Hash;
use Illuminate\Validation\ValidationException;


class AuthController extends Controller
{
    //new user registeration
    public function register (Request $request){
        $validated = $request->validate([
            'name' =>['required', 'string', 'max:100'],
            'phone' =>['required', 'string', 'max:20', 'unique:users,phone'],
            'password' =>['required', 'string', 'min:6'],
            'location' =>['nullable', 'string', 'max:225'],
            'payment_info' =>['nullable', 'string', 'max:225']
        ]);

        $user = User::create([
            'name' => $validated['name'],
            'phone' => $validated['phone'],
            'password' => Hash::make($validated['password']),
            'location' => $validated['location'] ?? null,
            'payment_info' => $validated['payment_info'] ?? null
        ]);

        if($user -> role != 'borrower'){
            $user -> forcefill(['role' => 'borrower']) -> save();
        }

        $token = $user -> createToken('auth_token') -> plainTextToken;

        return response()-> json([
            'message' => 'Account Created successfully',
            'user' => $user,
            'token' => $token,
        ] ,201);
    }

    //login for the user that already saved in the data base
    public function login(Request $request){
        $validated = $request -> validate([
            'phone' => ['required', 'string'],
            'password' => ['required', 'string']
        ]);

        $user = User::where('phone', $validated['phone'])->first();

        if(! $user || ! Hash::check($validated['password'], $user -> password)){
            throw ValidationException :: withMessages([
                'phone' => ['phone number or password is not correct']
            ]);
        }

        $token = $user -> createToken('auth_token')-> plainTextToken;

        return response()->json([
            'message' => 'you have logged in successfully',
            'user' => $user,
            'token' => $token,
        ] ,200);
    }

    
    public function logout(Request $request){
        $request -> user() -> currentAccessToken() -> delete();
        return response() -> json([
            'message' => 'you have logged out successfully',
        ] , 200);
    }
}
