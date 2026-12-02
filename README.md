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

## Run and deploy the web app

Run locally with:

```powershell
flutter run -d chrome
```

Netlify is configured by the root `netlify.toml`. Set the Netlify site root
directory to the repository root; the config installs Flutter, builds the
release web app, and publishes `build/web`. The default API is
`https://intern-management-app-gws.vercel.app/api`. If the API host changes,
set the Netlify environment variable `API_BASE_URL` to the new public API base
URL, including `/api`.
