# Noctalia Quota

A Noctalia bar widget and terminal command for checking Antigravity, Claude and Codex usage. Each bar shows quota used; the tick shows how much of the session or week has elapsed. Reset times use your local time zone.

## Install

Use Noctalia 5.8 or later, Python 3.9+ and at least one signed-in CLI (`agy`, `claude` or `codex`). The CLIs must be on Noctalia's `PATH`.

```sh
noctalia msg plugins source add noctalia-quota git https://github.com/dommcdev/noctalia-quota
noctalia msg plugins enable dominic/quota
```

Add **Usage quota** to your bar in Noctalia settings. You can change the default sparkles icon there.

- Hover for percentages.
- Click for the full panel.
- Click the refresh button or right-click the bar icon to check immediately. Automatic checks run every five minutes and on wake, unless usage was checked in the last minute.

## Terminal

From a checkout, run the bundled script directly. It uses only the Python standard library and the providers' own CLIs.

```sh
./quota/quota
./quota/quota claude codex
./quota/quota --json
```

The provider marks belong to Google, Anthropic and OpenAI. This is an independent plugin.
