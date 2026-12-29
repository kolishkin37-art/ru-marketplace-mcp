# Локальный сервер CensorShop на Windows 11

## Подготовка
1. Установи Docker Desktop для Windows и включи WSL 2 backend.
2. Запусти Docker Desktop и дождись статуса Engine running.
3. Убедись, что на ПК есть не менее 4 GB свободной оперативной памяти для контейнера с Chromium (лучше больше).

## Запуск
Открой PowerShell в корне репозитория и выполни:

```powershell
Set-ExecutionPolicy -Scope Process Bypass
.\deploy\windows\start-censorshop.ps1
```

Скрипт создаст локальный `deploy/windows/.env` с криптографически случайным bearer token и соберёт контейнер. Файл .env не коммитить и не пересылать.

## Проверка
```powershell
docker compose -f deploy/windows/docker-compose.yml ps
docker compose -f deploy/windows/docker-compose.yml logs -f marketplace
curl.exe -4 https://ifconfig.co/json
```

IP из последней команды должен соответствовать российскому интернет-подключению ПК. Это проверяет выход ПК, но не гарантирует, что маркетплейс отдаст результаты.

## Телефон в той же Wi-Fi сети
Узнай IPv4 ПК командой `ipconfig`. После этого endpoint будет `http://<IPv4-ПК>:8000/mcp`. Разреши входящие TCP 8000 только для профиля Private в Windows Defender Firewall; не создавай правило для Public и не пробрасывай порт на роутере. Передача токена должна оставаться защищённой; для недоверенной Wi-Fi сети используй VPN-туннель, а не открытый порт.

## Важное ограничение
Контейнер запускает MCP endpoint `/mcp`, а не REST `POST /search`. Android нельзя направлять на `/mcp` как на REST API. Следующий этап — добавить небольшой REST-адаптер с bearer auth, который вызывает инструмент `compare_prices` и отдаёт Android нормализованный JSON. Только после этого подключать приложение и проверять живые ответы WB, Ozon и Яндекс Маркета.
