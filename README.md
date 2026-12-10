<p align="center">
  <img height="256" alt="Reins app icon" src="https://github.com/user-attachments/assets/664603c9-d6b5-428e-bbe2-973007988090" />
</p>

<h1 align="center">Reins</h1>
<p align="center">AI chat for iPhone, iPad and Mac.</p>

<p align="center">
  <a href="https://apps.apple.com/app/id6739738501">
    <img src="https://github.com/user-attachments/assets/fd7d615d-46c1-4266-b558-fb8e42555b04" alt="Download on the App Store" height="88">
  </a>
</p>

<hr>

<p align="center">
  <img alt="Reins screenshots" src="https://github.com/user-attachments/assets/3def3420-90b2-4fa9-a63c-45ef7b202d4f" />
</p>

> **Modified fork**
>
> This project is a modified fork of [Reins](https://github.com/ibrahimcetin/reins).
> It is licensed under the **GNU General Public License v3.0** - see [LICENSE](LICENSE).
> Copyright (C) the original Reins authors.
> Modifications Copyright (C) 2026 anying-love.
> This program comes with ABSOLUTELY NO WARRANTY.

## About

Reins is an AI chat app for iPhone, iPad and Mac. It talks to any OpenAI-compatible API endpoint — fill in the base URL and your API key, and the app discovers the available models for you. Every chat has its own model, system prompt and settings, so each conversation works the way you want.

No login. No data collection. Your chats are stored on your device and are sent only to the API endpoint you configured.

## Getting Started

Open **Settings → API** and fill in two fields:

- **API address** — the base URL of your endpoint, for example `https://api.example.com`, `https://api.example.com/v1` or `https://api.example.com/v1/chat/completions`. All three forms are normalized to the same root, and `/v1` is never duplicated. The address must use `https` — plaintext `http://` is refused, because your key would travel unencrypted.
- **API key** — sent as `Authorization: Bearer <key>`. It is never placed in a URL and never written to a log.

Saving the settings tests the connection and fetches the model list automatically. The model itself is chosen on the main screen: tap the model in the title bar to pick one from the list, or search for it by name. If the endpoint does not implement `/models`, the app says so and lets you type the model name manually.

## Features

- **Any OpenAI-compatible endpoint:** Works with OpenAI, Azure OpenAI gateways, OpenRouter, Together, Groq, vLLM, LM Studio and other servers that implement `/models` and `/chat/completions`.
- **Streaming responses:** Responses stream in as they are generated, including models that expose a separate reasoning field.
- **Per-chat configuration:** Set the system prompt, model, temperature and more for each conversation.
- **Attachments:** Send images alongside your message.
- **Thinking mode:** Reasoning returned by the model is rendered as a collapsible thought block.
- **Languages:** English, Chinese, French, Portuguese, Indonesian and Turkish.

## Privacy

Your API key is stored in the app's local settings on your device and is only ever sent to the endpoint you configured, in the `Authorization` header. The endpoint must speak `https`, so the key never crosses the network in plaintext. It is excluded from Android cloud backups and device-to-device transfers, so a restored backup asks you for the key again. Chat history stays in the app's local database. The content of your conversations is sent to that endpoint to generate responses — so treat it the way you would treat any third-party service you send data to.

## Have a Problem?

- [Open an issue](https://github.com/ibrahimcetin/reins/issues) on GitHub
- **Email**: [support@getreins.app](mailto:support@getreins.app)

## Links

- **Website**: https://getreins.app
- **Privacy Policy**: https://getreins.app/privacy
- **Terms of Use**: https://getreins.app/terms

---

This repository contains the source code of Reins up to version 1.3.4.
