#include "win32_window.h"

#include <dwmapi.h>
#include <flutter_windows.h>

#include "resource.h"

namespace {

// The Windows DPI API is supported on Windows 8.1 and later.
typedef HRESULT(WINAPI* GetDpiForMonitorFunc)(HMONITOR, UINT, UINT*, UINT*);

// A private helper that returns the DPI for the monitor the window is on.
UINT GetDpiForWindow(HWND window) {
  HMODULE user32 = LoadLibrary(L"user32.dll");
  if (user32 == nullptr) {
    return 96;
  }
  auto get_dpi_for_window = reinterpret_cast<decltype(&GetDpiForWindow)>(
      GetProcAddress(user32, "GetDpiForWindow"));
  UINT dpi = 96;
  if (get_dpi_for_window != nullptr) {
    dpi = get_dpi_for_window(window);
  }
  FreeLibrary(user32);
  return dpi;
}

}  // namespace

Win32Window::Win32Window() {}

Win32Window::~Win32Window() {
  Destroy();
}

bool Win32Window::Create(const std::wstring& title,
                         const Point& origin,
                         const Size& size) {
  title_ = title;
  Destroy();
  RegisterWindowClass();
  window_handle_ = CreateWindowHandle(title, origin, size);
  if (window_handle_ == nullptr) {
    return false;
  }
  Show();
  return true;
}

void Win32Window::Show() {
  ShowWindow(window_handle_, SW_SHOW);
  UpdateWindow(window_handle_);
  visible_ = true;
}

void Win32Window::Hide() {
  ShowWindow(window_handle_, SW_HIDE);
  visible_ = false;
}

void Win32Window::Destroy() {
  if (window_handle_ != nullptr) {
    DestroyWindow(window_handle_);
    window_handle_ = nullptr;
  }
  if (window_class_name_.length() != 0) {
    UnregisterClass(window_class_name_.c_str(), GetModuleHandle(nullptr));
    window_class_name_.clear();
  }
}

HWND Win32Window::GetHandle() {
  return window_handle_;
}

void Win32Window::SetTitle(const std::wstring& title) {
  title_ = title;
  if (window_handle_ != nullptr) {
    SetWindowText(window_handle_, title.c_str());
  }
}

std::wstring Win32Window::GetTitle() {
  return title_;
}

Win32Window::Size Win32Window::GetSize() {
  RECT rect = {};
  GetClientRect(window_handle_, &rect);
  return Size(rect.right - rect.left, rect.bottom - rect.top);
}

RECT Win32Window::GetClientArea() {
  RECT frame;
  GetClientRect(window_handle_, &frame);
  return frame;
}

void Win32Window::SetChildContent(HWND content) {
  SetParent(content, window_handle_);
  RECT frame = GetClientArea();
  MoveWindow(content, frame.left, frame.top, frame.right - frame.left,
             frame.bottom - frame.top, true);
  SetFocus(content);
}

void Win32Window::SetQuitOnClose(bool quit_on_close) {
  quit_on_close_ = quit_on_close;
  if (quit_on_close) {
    quit_on_close_callback = []() { PostQuitMessage(0); };
  } else {
    quit_on_close_callback = nullptr;
  }
}

bool Win32Window::OnCreate() {
  return true;
}

void Win32Window::OnDestroy() {
  if (quit_on_close_callback) {
    quit_on_close_callback();
  }
  Destroy();
}

void Win32Window::OnResize() {}

LRESULT Win32Window::MessageHandler(HWND window,
                                    UINT const message,
                                    WPARAM const wparam,
                                    LPARAM const lparam) noexcept {
  switch (message) {
    case WM_CREATE: {
      OnCreate();
      break;
    }
    case WM_DESTROY:
      OnDestroy();
      break;
    case WM_SIZE:
      OnResize();
      break;
    case WM_DPICHANGED: {
      // The suggested new size is in lparam.
      RECT* rect = reinterpret_cast<RECT*>(lparam);
      SetWindowPos(window, nullptr, rect->left, rect->top,
                   rect->right - rect->left, rect->bottom - rect->top,
                   SWP_NOZORDER | SWP_NOACTIVATE);
      break;
    }
  }
  return DefWindowProc(window, message, wparam, lparam);
}

LRESULT CALLBACK Win32Window::WndProc(HWND const window,
                                      UINT const message,
                                      WPARAM const wparam,
                                      LPARAM const lparam) noexcept {
  if (message == WM_NCCREATE) {
    auto window_struct = reinterpret_cast<CREATESTRUCT*>(lparam);
    SetWindowLongPtr(window, GWLP_USERDATA,
                     reinterpret_cast<LONG_PTR>(window_struct->lpCreateParams));

    auto that = static_cast<Win32Window*>(window_struct->lpCreateParams);
    EnableNonClientDpiScaling(window);
    that->window_handle_ = window;
  } else {
    auto that = reinterpret_cast<Win32Window*>(
        GetWindowLongPtr(window, GWLP_USERDATA));
    if (that != nullptr) {
      return that->MessageHandler(window, message, wparam, lparam);
    }
  }

  return DefWindowProc(window, message, wparam, lparam);
}

HWND Win32Window::CreateWindowHandle(const std::wstring& title,
                                     const Point& origin,
                                     const Size& size) {
  HWND window_handle = CreateWindowEx(
      0, window_class_name_.c_str(), title.c_str(), WS_OVERLAPPEDWINDOW,
      Scale(origin.x), Scale(origin.y), Scale(size.width), Scale(size.height),
      nullptr, nullptr, GetModuleHandle(nullptr), this);
  if (window_handle == nullptr) {
    return nullptr;
  }
  // Enable dark mode for the window.
  BOOL value = TRUE;
  ::DwmSetWindowAttribute(window_handle, DWMWA_USE_IMMERSIVE_DARK_MODE,
                          &value, sizeof(value));
  return window_handle;
}

void Win32Window::RegisterWindowClass() {
  window_class_name_ = L"FLUTTER_RUNNER_WIN32_WINDOW";

  WNDCLASS window_class = {};
  window_class.style = CS_HREDRAW | CS_VREDRAW;
  window_class.lpfnWndProc = WndProc;
  window_class.hInstance = GetModuleHandle(nullptr);
  window_class.hIcon =
      LoadIcon(window_class.hInstance, MAKEINTRESOURCE(IDI_APP_ICON));
  window_class.hCursor = LoadCursor(nullptr, IDC_ARROW);
  window_class.lpszClassName = window_class_name_.c_str();
  RegisterClass(&window_class);
}

UINT Win32Window::GetCurrentDPI() {
  return GetDpiForWindow(window_handle_);
}

unsigned int Win32Window::Scale(unsigned int value) {
  return MulDiv(value, GetCurrentDPI(), 96);
}
