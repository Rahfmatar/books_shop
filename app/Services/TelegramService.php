<?php

namespace App\Services;

use Illuminate\Support\Facades\Http;

class TelegramService
{
    public function sendMessage(string $chatId, string $message): bool
    {
        $token = config('services.telegram.bot_token') ?? env('TELEGRAM_BOT_TOKEN');

        if (empty($token)) {
            return false;
        }

        $response = Http::timeout(10)->post(
            "https://api.telegram.org/bot{$token}/sendMessage",
            [
                'chat_id' => $chatId,
                'text'    => $message,
            ]
        );

        return $response->successful();
    }
}