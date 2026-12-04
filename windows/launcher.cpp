// What the Start menu starts on Windows: oui_codew.exe starts the oui_code.exe beside it, and oui_calcw.exe
// oui_calc.exe, with what it was given and no console. They are programs of the console, to work in one, and Windows
// opens it for any such started from an icon, which shows for a moment before their window.
#include <windows.h>

#include <string>

int WINAPI WinMain(HINSTANCE, HINSTANCE, LPSTR, int)
{
    std::wstring path(32768, L'\0');
    path.resize(GetModuleFileNameW(nullptr, path.data(), static_cast<DWORD>(path.size())));
    // Without the "w" before ".exe".
    constexpr std::size_t ending{5};
    if(path.size() <= ending)
    {
        return 1;
    }
    const auto program{path.substr(0, path.size() - ending) + L".exe"};
    // The command line after the program's own name, which is in quotes when it has spaces.
    const std::wstring given{GetCommandLineW()};
    const auto name_end{!given.empty() && given.front() == L'"' ? given.find(L'"', 1) : given.find(L' ')};
    auto line{L'"' + program + L'"'};
    if(name_end != std::wstring::npos)
    {
        line += given.substr(name_end + (given.front() == L'"' ? 1 : 0));
    }
    STARTUPINFOW startup{};
    startup.cb = sizeof(startup);
    PROCESS_INFORMATION started{};
    if(!CreateProcessW(program.c_str(), line.data(), nullptr, nullptr, FALSE, DETACHED_PROCESS, nullptr, nullptr,
                       &startup, &started))
    {
        MessageBoxW(nullptr, (L"Could not start " + program).c_str(), L"OUI", MB_ICONERROR);
        return 1;
    }
    // Its window may come to the front, as this one's would have.
    AllowSetForegroundWindow(started.dwProcessId);
    CloseHandle(started.hThread);
    CloseHandle(started.hProcess);
    return 0;
}
