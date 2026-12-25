<?php

namespace App\Http\Controllers;

use App\Models\OtpCode;
use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Http;

class TelegramWebhookController extends Controller
{
    public function handle(Request $request)
    {

        $message = $request->input('message');

        if (!$message) {
            return response()->json(['ok' => true]);
        }

        $chatId = data_get($message, 'chat.id');
        $text = trim((string)data_get($message, 'text', ''));

        if ($chatId && str_starts_with($text, '/start')) {
            $userId = (int) trim(str_replace('/start', '', $text));
            $user = User::find($userId);

            if ($user) {
                $user->forceFill(['telegram_chat_id' => (string) $chatId])->save();

                $token = config('services.telegram.bot_token') ?: env('TELEGRAM_BOT_TOKEN');

                if ($token) {
                    Http::post("https://api.telegram.org/bot{$token}/sendMessage", [
                        'chat_id' => $chatId,
                        'text' => 'your account has been linked successfully;you can now return to the app to continue the verification process'
                    ]);

                    $otp = OtpCode::where('user_id', $user->id)
                        ->where('used', false)
                        ->where('type','register')
                        ->where('expires_at', '>=', now())
                        ->latest()
                        ->first();
                    if ($otp) {
                        Http::post("https://api.telegram.org/bot{$token}/sendMessage", [
                            'chat_id' => $chatId,
                            'text' => "your verification code ({$otp->type}) is : {$otp->code}\nvalid for 5 minutes"
                        ]);
                    }
                }
            }
        }
        return response()->json(['ok' => true]);
    }
}
