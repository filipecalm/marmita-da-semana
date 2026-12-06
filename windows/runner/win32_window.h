#ifndef RUNNER_WIN32_WINDOW_H_
#define RUNNER_WIN32_WINDOW_H_

#include <windows.h>

#include <functional>
#include <memory>
#include <string>

// A class encapsulating the Windows window, and the interactions with it.
class Win32Window {
 public:
  struct Point {
    unsigned int x;
    unsigned int y;
    Point(unsigned int x, unsigned int y) : x(x), y(y) {}
  };

  struct Size {
    unsigned int width;
    unsigned int height;
    Size(unsigned int width, unsigned int height)
        : width(width), height(height) {}
  };

  Win32Window();
  virtual ~Win32Window();

  // Creates and shows this window.
  bool Create(const std::wstring& title, const Point& origin, const Size& size);

  // Shows or hides this window.
  void Show();
  void Hide();

  // Handler for messages received on the window.
  virtual LRESULT MessageHandler(HWND window,
                                 UINT const message,
                                 WPARAM const wparam,
                                 LPARAM const lparam) noexcept;

  // Releases OS resources associated with the window.
  void Destroy();

  // Returns the backing window handle.
  HWND GetHandle();

  // Set the title of the window.
  void SetTitle(const std::wstring& title);

  // Returns the title of the window.
  std::wstring GetTitle();

  // Returns the current size of the window.
  Size GetSize();

  // Returns the client area of the window.
  RECT GetClientArea();

  // Sets the child content of the window.
  void SetChildContent(HWND content);

  // Sets whether the window closes the application when it is closed.
  void SetQuitOnClose(bool quit_on_close);

  // Called when the window is created.
  virtual bool OnCreate();

  // Called when the window is being destroyed.
  virtual void OnDestroy();

  // Called when the window is resized.
  virtual void OnResize();

  // The delegate for the window, which is called when the window is closed.
  std::function<void()> quit_on_close_callback;

 protected:
  // The window procedure for this window.
  static LRESULT CALLBACK WndProc(HWND const window,
                                  UINT const message,
                                  WPARAM const wparam,
                                  LPARAM const lparam) noexcept;

  // Creates the window with the given parameters.
  HWND CreateWindowHandle(const std::wstring& title,
                          const Point& origin,
                          const Size& size);

  // Registers the window class.
  void RegisterWindowClass();

  // Returns the DPI for the monitor that the window is on.
  UINT GetCurrentDPI();

  // Scales the given value by the current DPI.
  unsigned int Scale(unsigned int value);

  // The window handle.
  HWND window_handle_ = nullptr;

  // The window class name.
  std::wstring window_class_name_;

  // Whether the window is currently visible.
  bool visible_ = false;

 private:
  // The window title.
  std::wstring title_;

  // Whether the application should quit when the window is closed.
  bool quit_on_close_ = false;
};

#endif  // RUNNER_WIN32_WINDOW_H_
