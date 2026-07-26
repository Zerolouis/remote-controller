#include "flutter_window.h"

#include <optional>
#include <windowsx.h>

#include "flutter/generated_plugin_registrant.h"

FlutterWindow::FlutterWindow(const flutter::DartProject& project)
    : project_(project) {}

FlutterWindow::~FlutterWindow() {}

bool FlutterWindow::OnCreate() {
  if (!Win32Window::OnCreate()) {
    return false;
  }

  RECT frame = GetClientArea();

  // The size here must match the window dimensions to avoid unnecessary surface
  // creation / destruction in the startup path.
  flutter_controller_ = std::make_unique<flutter::FlutterViewController>(
      frame.right - frame.left, frame.bottom - frame.top, project_);
  // Ensure that basic setup of the controller was successful.
  if (!flutter_controller_->engine() || !flutter_controller_->view()) {
    return false;
  }
  RegisterPlugins(flutter_controller_->engine());
  window_channel_ =
      std::make_unique<flutter::MethodChannel<flutter::EncodableValue>>(
          flutter_controller_->engine()->messenger(),
          "remote_controller/window",
          &flutter::StandardMethodCodec::GetInstance());
  window_channel_->SetMethodCallHandler(
      [this](const auto& call, auto result) {
        const auto handle = GetHandle();
        if (call.method_name() == "minimize") {
          ShowWindow(handle, SW_MINIMIZE);
        } else if (call.method_name() == "toggleMaximize") {
          ShowWindow(handle, IsZoomed(handle) ? SW_RESTORE : SW_MAXIMIZE);
        } else if (call.method_name() == "close") {
          PostMessage(handle, WM_CLOSE, 0, 0);
        } else if (call.method_name() == "startDrag") {
          ReleaseCapture();
          SendMessage(handle, WM_NCLBUTTONDOWN, HTCAPTION, 0);
        } else {
          result->NotImplemented();
          return;
        }
        result->Success();
      });
  SetChildContent(flutter_controller_->view()->GetNativeWindow());

  flutter_controller_->engine()->SetNextFrameCallback([&]() {
    this->Show();
  });

  // Flutter can complete the first frame before the "show window" callback is
  // registered. The following call ensures a frame is pending to ensure the
  // window is shown. It is a no-op if the first frame hasn't completed yet.
  flutter_controller_->ForceRedraw();

  return true;
}

void FlutterWindow::OnDestroy() {
  if (flutter_controller_) {
    window_channel_.reset();
    flutter_controller_ = nullptr;
  }

  Win32Window::OnDestroy();
}

LRESULT
FlutterWindow::MessageHandler(HWND hwnd, UINT const message,
                              WPARAM const wparam,
                              LPARAM const lparam) noexcept {
  // Give custom window chrome first refusal so Flutter cannot consume native
  // resize hit targets as ordinary client-area pointer events.
  switch (message) {
    case WM_NCCALCSIZE:
      if (wparam == TRUE) {
        return 0;
      }
      break;
    case WM_NCHITTEST: {
      if (IsZoomed(hwnd)) {
        return HTCLIENT;
      }
      RECT rect;
      GetWindowRect(hwnd, &rect);
      const auto dpi = GetDpiForWindow(hwnd);
      const int border = MulDiv(8, dpi, 96);
      const POINT point = {GET_X_LPARAM(lparam), GET_Y_LPARAM(lparam)};
      const bool left = point.x < rect.left + border;
      const bool right = point.x >= rect.right - border;
      const bool top = point.y < rect.top + border;
      const bool bottom = point.y >= rect.bottom - border;
      if (top && left) return HTTOPLEFT;
      if (top && right) return HTTOPRIGHT;
      if (bottom && left) return HTBOTTOMLEFT;
      if (bottom && right) return HTBOTTOMRIGHT;
      if (left) return HTLEFT;
      if (right) return HTRIGHT;
      if (top) return HTTOP;
      if (bottom) return HTBOTTOM;
      return HTCLIENT;
    }
    case WM_GETMINMAXINFO: {
      auto* min_max = reinterpret_cast<MINMAXINFO*>(lparam);
      const auto dpi = GetDpiForWindow(hwnd);
      min_max->ptMinTrackSize.x = MulDiv(900, dpi, 96);
      min_max->ptMinTrackSize.y = MulDiv(600, dpi, 96);

      const HMONITOR monitor = MonitorFromWindow(hwnd, MONITOR_DEFAULTTONEAREST);
      MONITORINFO monitor_info{sizeof(MONITORINFO)};
      if (GetMonitorInfo(monitor, &monitor_info)) {
        const RECT work = monitor_info.rcWork;
        const RECT bounds = monitor_info.rcMonitor;
        min_max->ptMaxPosition.x = work.left - bounds.left;
        min_max->ptMaxPosition.y = work.top - bounds.top;
        min_max->ptMaxSize.x = work.right - work.left;
        min_max->ptMaxSize.y = work.bottom - work.top;
      }
      return 0;
    }
  }

  // Give Flutter, including plugins, an opportunity to handle all remaining
  // window messages.
  if (flutter_controller_) {
    std::optional<LRESULT> result =
        flutter_controller_->HandleTopLevelWindowProc(hwnd, message, wparam,
                                                      lparam);
    if (result) {
      return *result;
    }
  }

  switch (message) {
    case WM_FONTCHANGE:
      flutter_controller_->engine()->ReloadSystemFonts();
      break;
  }

  return Win32Window::MessageHandler(hwnd, message, wparam, lparam);
}
