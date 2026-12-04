# Class Booking App

A Flutter class-booking demo backed by a small PHP REST API.

## Run the PHP API

PHP 8.1 or newer is recommended.

```sh
php -S localhost:8080 -t backend/public backend/public/index.php
```

The available classes and demo user are exposed at:

```text
GET http://localhost:8080/api/classes
GET http://localhost:8080/api/users/demo-user-1
GET http://localhost:8080/api/users/demo-user-2
```

Any unsupported method returns `405 Method Not Allowed`, and unknown resources
return `404 Not Found`.

## Run the Flutter app

For the iOS Simulator:

```sh
flutter run
```

For the Android Emulator, override localhost with Android's host alias:

```sh
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8080
```

Set `API_BASE_URL` to the deployed HTTPS API URL for other environments.
The profile and available classes are loaded from the REST API. Booking
selections remain locally persisted.
