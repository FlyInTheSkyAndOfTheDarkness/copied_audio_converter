# Руководство по установке и интеграции с n8n

Этот документ описывает, как развернуть Carubbi Audio Converter API на вашем сервере с использованием Docker и настроить интеграцию с n8n.

## Предварительные требования

1.  **Сервер** (VPS/VDS) с ОС Linux (Ubuntu/Debian/CentOS).
2.  **Docker** и **Docker Compose**, установленные на сервере.
3.  **Git** (для клонирования репозитория) или возможность загрузить файлы.

---

## Часть 1: Установка на сервер

### Шаг 1: Подготовка файлов
Загрузите содержимое этого репозитория на ваш сервер. Если вы используете git:
```bash
git clone https://github.com/rcarubbi/Carubbi-AudioConverter-Api.git
cd Carubbi-AudioConverter-Api
# Убедитесь, что вы используете версию с добавленными Dockerfile и docker-compose.yml
```

### Шаг 2: Запуск через Docker Compose
Находясь в папке с проектом, выполните команду:
```bash
docker-compose up -d --build
```
Эта команда соберет Docker-образ (это может занять несколько минут) и запустит контейнер в фоновом режиме.

### Шаг 3: Проверка работы
После запуска API будет доступно на порту **5000**.
Проверьте, что контейнер работает:
```bash
docker ps
```
Вы должны увидеть контейнер `audio-converter` со статусом `Up`.

Теперь API доступно по адресу: `http://IP-ВАШЕГО-СЕРВЕРА:5000`
Swagger UI (документация): `http://IP-ВАШЕГО-СЕРВЕРА:5000/swagger`

---

## Часть 2: Интеграция с n8n

Мы будем использовать узел **HTTP Request** в n8n для отправки аудиофайла на конвертацию.

### Сценарий: Конвертация аудио (например, из Telegram/WhatsApp в OGG)

Предположим, у вас есть бинарные данные аудиофайла в предыдущем узле (например, `Telegram Trigger` или `Get File`).

#### Настройка узла HTTP Request:

1.  **Method**: `POST`
2.  **URL**: `http://IP-ВАШЕГО-СЕРВЕРА:5000/Conversion`
3.  **Authentication**: `None` (если вы не настраивали авторизацию на уровне reverse proxy)
4.  **Send Query Parameters**: Включите.
    *   **Parameter Name**: `to`
    *   **Value**: `ogg` (или `mp3`, `wav` — нужный вам формат)
5.  **Send Body**: Включите.
6.  **Body Content Type**: `n8n Form-Data` (Важно!).
    *   В этом режиме появится раздел **Form Parameters**.
    *   Нажмите **Add Parameter**.
    *   **Name**: `source`
    *   **Parameter Type**: `Binary File` (или `Files` в новых версиях).
    *   **Input Data Field Name**: Укажите имя свойства с бинарными данными из предыдущего узла (по умолчанию часто `data` или имя файла).
7.  **Response Format**: `File` (или `Binary`).
    *   **Put Output File in Field**: `data` (или любое имя, например `converted_audio`).

#### Пример получения результата:
После выполнения этого узла, в выходных данных (`converted_audio`) у вас будет лежать конвертированный файл, который можно отправить дальше (например, в Telegram, OpenAI Whisper и т.д.).

### Советы по безопасности
Для продакшн-окружения рекомендуется не открывать порт 5000 напрямую в интернет, а настроить **Reverse Proxy** (Nginx/Traefik) с SSL-сертификатом, чтобы запросы шли через `https://your-domain.com`.

Пример конфига для Nginx:
```nginx
server {
    server_name converter.yourdomain.com;
    
    location / {
        proxy_pass http://localhost:5000;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        client_max_body_size 50M; # Увеличьте лимит для больших файлов
    }
}
```
После настройки прокси, URL в n8n изменится на `https://converter.yourdomain.com/Conversion`.
