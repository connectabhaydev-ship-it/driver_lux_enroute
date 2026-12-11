# WebView and image viewer plan

Date: 2026-12-11 · Branch: `fix/2026-12-11-customer-driver-fixes` · Status: Done (ported from the customer app)

- **Goal:** static pages open inside the app (Login Terms / Privacy, Settings Disclaimer / Terms), and chat photos open full screen.
- **Files:** `core/widgets/web_view/`, `core/widgets/image_viewer/`, `common_routes.dart` (`/web-page`, `/image-viewer`), `StaticPage`, `WebPageStatus`. Pages come from `GET /api/webview/:status` (public, redirects to the page).
- **Open:** the development backend has no pages yet (`GET /api/webview` returns an empty list, each page 400 "Invalid status"), so every page shows the error state until they are added. Help, Copyright and Refund Policy have no entry point in the design.
