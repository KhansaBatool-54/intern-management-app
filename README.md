# intern_management

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

## Run and build for web

The app uses `https://intern-management-app-gws.vercel.app/api` by default.
Run locally with:

```powershell
flutter run -d chrome
```

For another API host, pass its base URL at build/run time:

```powershell
flutter run -d chrome --dart-define=API_BASE_URL=https://your-api.example.com/api
flutter build web --release
```

The web build is generated in `build/web`. Set `API_BASE_URL` as a
`--dart-define` on the build command if the API host differs from the default.

## Deploy to Netlify

The root `netlify.toml` installs Flutter 3.41.7, builds the web app, and
publishes `build/web`. Netlify can build automatically on each push. If the
backend URL differs, set the Netlify environment variable `API_BASE_URL` to
the public API base URL, including `/api`.
