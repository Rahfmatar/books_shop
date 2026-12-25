<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use App\Models\User;
use App\Services\TelegramService;
use Illuminate\Support\Facades\Hash;
use Illuminate\Validation\ValidationException;
use App\Models\OtpCode;

class AuthController extends Controller
{
    public function __construct(private TelegramService $telegram) {}


    //new user registeration + send OTP 
    public function register(Request $request)
    {
        $validated = $request->validate([
            'name' => ['required', 'string', 'max:100'],
            'phone' => ['required', 'string', 'max:20', 'unique:users,phone'],
            'password' => ['required', 'string', 'min:6'],
            'location' => ['nullable', 'string', 'max:225'],
            'payment_info' => ['nullable', 'string', 'max:225']
        ]);

        $user = User::create([
            'name' => $validated['name'],
            'phone' => $validated['phone'],
            'password' => Hash::make($validated['password']),
            'location' => $validated['location'] ?? null,
            'payment_info' => $validated['payment_info'] ?? null,
            'is_verified' => false
        ]);

        if ($user->role != 'borrower') {
            $user->forceFill(['role' => 'borrower'])->save();
        }

        $otp = $this->createAndSendOtp($user, 'register');
        $tg = $this->buildTelegramLink($user);

        return response()->json([
            'message' => $otp['sent']
                ? 'account created successfully. OTP sent to Telegram.'
                : 'account created successfully. Link Telegram first to receive OTP.',
            'requires_verification' => true,
            'otp_sent' => $otp['sent'],
            'telegram_link' => $tg['link'],
            'telegram_message' => $tg['message'],
            'user' => $user,
        ], 201);
    }

    public function verifyRegisterOtp(Request $request)
    {
        $validated = $request->validate([
            'phone' => ['required', 'string', 'max:20'],
            'code' => ['required', 'digits:6']
        ]);

        $user = User::where('phone', $validated['phone'])->first();
        if (!$user) {
            return response()->json(['message' => 'user not found'], 404);
        }

        $otp = $this->findValidOtp($user->id, $validated['code'], 'register');

        if (!$otp) {
            $tg = $this->buildTelegramLink($user);
            return response()->json([
                'message' => 'invalid or expired OTP',
                'telegram_link' => $tg['link'],
                'telegram_message' => $tg['message'],
            ], 422);
        }

        $user->update(['is_verified' => true]);
        $otp->update(['used' => true]);

        $token = $user->createToken('auth_token')->plainTextToken;

        return response()->json([
            'message' => 'Account verified successfully',
            'user' => $user,
            'token' => $token,
        ], 200);
    }

    //login for the user that already saved in the database
    public function login(Request $request)
    {
        $validated = $request->validate([
            'phone' => ['required', 'string'],
            'password' => ['required', 'string']
        ]);

        $user = User::where('phone', $validated['phone'])->first();

        if (! $user || ! Hash::check($validated['password'], $user->password)) {
            throw ValidationException::withMessages([
                'phone' => ['phone number or password is not correct']
            ]);
        }

        if (!$user->is_verified) {
            $otp = $this->createAndSendOtp($user, 'register');
            $tg = $this->buildTelegramLink($user);
            return response()->json([
                'message' => $otp['sent']
                    ? 'account is not verified. a new OTP has been sent to telegram.'
                    : 'account is not verified. open the telegram bot to link your account and recieve OTP',
                'requires_verification' => true,
                'otp_sent' => $otp['sent'],
                'telegram_link' => $tg['link'],
                'telegram_message' => $tg['message'],
            ], 403);
        }

        $token = $user->createToken('auth_token')->plainTextToken;

        return response()->json([
            'message' => 'you have logged in successfully',
            'user' => $user,
            'token' => $token,
        ], 200);
    }

    //forgot password + send OTP via Telegram
    public function forgotPassword(Request $request)
    {
        $validated = $request->validate([
            'phone' => ['required', 'string', 'exists:users,phone']
        ]);
        $user = User::where('phone', $validated['phone'])->first();
        $otp = $this->createAndSendOtp($user, 'reset_password');
        $tg = $this->buildTelegramLink($user);


        if (!$otp['sent']) {
            return response()->json([
                'message' => 'telegram chat is not linked for this account.open the bot to link it',
                'requires_verification' => true,
                'otp_sent' => false,
                'telegram_link' => $tg['link'],
                'telegram_message' => $tg['message'],
            ], 422);
        }
        return response()->json([
            'message' => 'OTP sent to Telegram',
            'requires_verification' => true,
            'otp_sent' => true,
            'telegram_link' => $tg['link'],
            'telegram_message' => $tg['message'],
        ], 200);
    }

    public function resendOtp(Request $request)
    {
        $validated = $request->validate([
            'phone' => ['required', 'string', 'exists:users,phone'],
            'type'  => ['required', 'in:register,reset_password'],
        ]);

        $user   = User::where('phone', $validated['phone'])->first();
        $tg = $this->buildTelegramLink($user);

        if ($validated['type'] === 'register' && $user->is_verified) {
            return response()->json([
                'message'       => 'Account is already verified.',
                'telegram_link' => $tg['link'],
                'telegram_message' => $tg['message'],
            ], 409);
        }

        $otp = $this->createAndSendOtp($user, $validated['type']);

        if (!$otp['sent']) {
            return response()->json([
                'message'               => 'Telegram chat is not linked for this account. Open the bot to link it.',
                'requires_verification' => true,
                'otp_sent'              => false,
                'telegram_link' => $tg['link'],
                'telegram_message' => $tg['message'],
            ], 422);
        }

        return response()->json([
            'message'               => 'OTP resent to Telegram.',
            'requires_verification' => true,
            'otp_sent'              => true,
            'telegram_link' => $tg['link'],
            'telegram_message' => $tg['message'],
        ], 200);
    }


    //reset password using OTP
    public function resetPassword(Request $request)
    {
        $validated = $request->validate([
            'phone' => ['required', 'string', 'exists:users,phone'],
            'code' => ['required', 'digits:6'],
            'password' => ['required', 'string', 'min:6', 'confirmed']
        ]);

        $user = User::where('phone', $validated['phone'])->first();
        $otp = $this->findValidOtp($user->id, $validated['code'], 'reset_password');

        if (!$otp) {
            $tg = $this->buildTelegramLink($user);
            return response()->json([
                'message' => 'invalid or expired OTP',
                'telegram_link' => $tg['link'],
                'telegram_message' => $tg['message'],
            ], 422);
        }

        $user->update(['password' => Hash::make($validated['password'])]);
        $otp->update(['used' => true]);

        return response()->json(['message' => 'password reset successfully'], 200);
    }

    public function logout(Request $request)
    {
        $request->user()->currentAccessToken()->delete();
        return response()->json([
            'message' => 'you have logged out successfully',
        ], 200);
    }

    private function buildTelegramLink(User $user): ?array
    {
        $botUsername = trim((string)(config('services.telegram.bot_username') ?? env('TELEGRAM_BOT_USERNAME', '')));
        $botUsername = ltrim($botUsername, '@');

        return [
            'link' => $botUsername ? "https://t.me/{$botUsername}" : null,
            'message' => "open the bot then send the following message to link your account : /start {$user->id}",
        ];
    }



    private function createAndSendOtp(User $user, string $type): array
    {
        OtpCode::where('user_id', $user->id)
            ->where('type', $type)
            ->where('used', false)
            ->update(['used' => true]);

        $code = (string) random_int(100000, 999999);

        OtpCode::create([
            'user_id'    => $user->id,
            'code'       => $code,
            'type'       => $type,
            'expires_at' => now()->addMinutes(5),
            'used'       => false,
        ]);

        $sent = false;
        if (!empty($user->telegram_chat_id)) {
            $sent = $this->telegram->sendMessage(
                $user->telegram_chat_id,
                "Your verification code ({$type}) is: {$code}\nValid for 5 minutes."
            );
        }

        return ['code' => $code, 'sent' => $sent];
    }

    private function findValidOtp(int $userId, string $code, string $type): ?OtpCode
    {
        return OtpCode::where('user_id', $userId)
            ->where('code', $code)
            ->where('type', $type)
            ->where('used', false)
            ->where('expires_at', '>=', now())
            ->latest()
            ->first();
    }
}
