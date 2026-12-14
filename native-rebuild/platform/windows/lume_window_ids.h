#pragma once
#include <windows.h>
#include <cwchar>

// Names Lume's windows use to recognise each other: window properties and
// class names that more than one file (or process: the material DLL, the
// minimize hook, the installer's shutdown helper) depends on. Changing a
// value here changes it for every user at once; the values are a contract
// with already-running older processes and tests, so do not rename them.
// Classes used only inside one file stay private to that file.
namespace lume::window_ids {

// Window properties.
// A desktop widget: takes part in desktop-level stacking and snapping.
inline constexpr wchar_t DesktopWidgetProp[] = L"LandeskDesktopWidget";
// A desktop widget that always stays at the bottom of that layer, under the
// Dock and every other widget, and is never raised by a click.
inline constexpr wchar_t DesktopBottomProp[] = L"LandeskDesktopBottom";
// A desktop widget that holds desktop icons (the icon organizer): it stays
// above every ordinary widget and below the Dock, whatever was clicked last.
inline constexpr wchar_t DesktopShelfProp[] = L"LandeskDesktopShelf";
// A Landesk window that takes dropped files (the island's file tray, the 时光
// widget, the Dock icon layer): an icon dragged out of the organizer is handed to it as a file,
// as to another program, instead of being kept back as over the desktop.
inline constexpr wchar_t FileDropProp[] = L"LandeskFileDrop";
// On a click-through display window: the desktop widget it draws for. It
// shares that widget's place in the desktop layer, directly below it.
inline constexpr wchar_t DesktopCompanionOwnerProp[] = L"LandeskDesktopCompanionOwner";
// A window that owns a glass material instance.
inline constexpr wchar_t GlassOwnerProp[] = L"LandeskGlassOwner";
// On a glass surface window: the HWND it renders glass for.
inline constexpr wchar_t GlassSurfaceOwnerProp[] = L"LandeskGlassSurfaceOwner";
// Coalesces UI requests while the material's own thread is busy rendering.
inline constexpr wchar_t GlassRestackPendingProp[] = L"LandeskGlassRestackPending";
// The icon HWND supplies the stable length of the Dock's frosted canvas.
inline constexpr wchar_t DockHorizontalStageProp[] = L"LandeskDockHorizontalStage";
inline constexpr wchar_t DockVerticalStageProp[] = L"LandeskDockVerticalStage";
// Runtime-only display policy; never changes the persisted enabled preference.
inline constexpr wchar_t LayerSuppressedProp[] = L"LandeskLayerSuppressed";
inline constexpr wchar_t LayerRoleProp[] = L"LandeskLayerRole";
// Fully covered desktop content; independent of layer suppression/visibility.
inline constexpr wchar_t ContentOccludedProp[] = L"LandeskContentOccluded";

// Class names.
// Every native desktop surface (Dock, clock, calendar, widgets) starts with this.
inline constexpr wchar_t DesktopClassPrefix[] = L"LandeskNativeDesktop";
inline constexpr wchar_t AnimationOwnerProperty[] = L"Landesk.MinimizeAnimation.Active.v1";
inline constexpr wchar_t DockIconsClass[] = L"LandeskNativeDesktopDock";
inline constexpr wchar_t DockBarClass[] = L"LandeskNativeDesktopDockBar";
inline constexpr wchar_t LaunchpadClass[] = L"LandeskDockLaunchpad";
inline constexpr wchar_t CollectionPopupClass[] = L"LandeskDockCollectionPopup";
inline constexpr wchar_t WidgetMenuClass[] = L"LandeskWidgetMenuWindow";
inline constexpr wchar_t ManagerClass[] = L"LandeskOriginalPageWindow";
inline constexpr wchar_t TrayClass[] = L"LandeskNativeApplicationTray";
inline constexpr wchar_t GlassSurfaceClass[] = L"LandeskSharedMaterialSurfaceV1";

// Private messages that cross a window or process boundary. A receiver must
// never reuse one of these numbers for its own private message. Values are
// unchanged from before they were collected here.
// Posted by a second LumeShell to the running tray window: open the manager.
inline constexpr UINT TrayOpenMessage = WM_APP + 42;
// Posted to the shell's UI thread (no window): drain queued music work.
inline constexpr UINT ShellWakeMessage = WM_APP + 43;
// Ask a material worker to recheck its current owner and desktop companions.
inline constexpr UINT GlassRestackMessage = WM_APP + 1;
// Also cross-window, defined beside their protocols and checked below:
// widget_snap::Message/CancelMessage (WM_APP+0x6a4/0x6a5, sent between
// desktop widgets) and LumeMaterialStatusChangedMessage (WM_APP+0x5a0, posted
// by LumeGlass.dll to the window owning the glass).

inline bool HasDesktopClassPrefix(const wchar_t* name) {
    return name && wcsncmp(name, DesktopClassPrefix, sizeof(DesktopClassPrefix) / sizeof(wchar_t) - 1) == 0;
}
inline bool IsClass(HWND window, const wchar_t* name) {
    wchar_t actual[64]{};
    return GetClassNameW(window, actual, 64) && wcscmp(actual, name) == 0;
}

}  // namespace lume::window_ids
