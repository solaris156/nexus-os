#include <SDL.h>
#include <SDL_ttf.h>

#include <algorithm>
#include <cctype>
#include <cstdlib>
#include <filesystem>
#include <fstream>
#include <iostream>
#include <cstdint>
#include <cerrno>
#include <string>
#include <set>
#include <sys/types.h>
#include <sys/wait.h>
#include <unistd.h>
#include <utility>
#include <vector>

namespace fs = std::filesystem;

struct SystemEntry {
    std::string id;
    std::string name;
    std::string core;
    std::vector<std::string> extensions;
    std::vector<fs::path> roms;
};

static const SDL_Color C_BG{13, 18, 27, 255};
static const SDL_Color C_PANEL{23, 31, 44, 255};
static const SDL_Color C_CARD{31, 42, 58, 255};
static const SDL_Color C_SELECTED{28, 105, 111, 255};
static const SDL_Color C_ACCENT{64, 218, 194, 255};
static const SDL_Color C_TEXT{239, 244, 249, 255};
static const SDL_Color C_MUTED{151, 166, 184, 255};
static const SDL_Color C_WARN{255, 190, 90, 255};

static std::string trim(const std::string &s) {
    const auto first = s.find_first_not_of(" \t\r\n");
    if (first == std::string::npos) return {};
    const auto last = s.find_last_not_of(" \t\r\n");
    return s.substr(first, last - first + 1);
}

static std::vector<std::string> split(const std::string &s, char delim) {
    std::vector<std::string> out;
    std::string part;
    for (char ch : s) {
        if (ch == delim) {
            out.push_back(trim(part));
            part.clear();
        } else {
            part += ch;
        }
    }
    out.push_back(trim(part));
    return out;
}

static std::string lower(std::string s) {
    std::transform(s.begin(), s.end(), s.begin(),
                   [](unsigned char c) { return static_cast<char>(std::tolower(c)); });
    return s;
}

static std::vector<SystemEntry> loadSystems() {
    std::vector<SystemEntry> systems;
    std::ifstream in("/etc/nexus/systems.conf");
    std::string line;
    while (std::getline(in, line)) {
        line = trim(line);
        if (line.empty() || line[0] == '#') continue;
        auto fields = split(line, '|');
        if (fields.size() != 4) continue;
        SystemEntry item;
        item.id = fields[0];
        item.name = fields[1];
        item.core = fields[2];
        item.extensions = split(fields[3], ',');
        systems.push_back(std::move(item));
    }
    SystemEntry resume;
    resume.id = "resume";
    resume.name = "Wznów ostatnią grę";
    systems.push_back(std::move(resume));
    SystemEntry appManager;
    appManager.id = "apps";
    appManager.name = "Aplikacje";
    systems.push_back(std::move(appManager));
    SystemEntry portMaster;
    portMaster.id = "portmaster";
    portMaster.name = "PortMaster";
    systems.push_back(std::move(portMaster));
    SystemEntry settings;
    settings.id = "settings";
    settings.name = "Ustawienia";
    systems.push_back(std::move(settings));
    return systems;
}

static std::string upper(std::string s) {
    std::transform(s.begin(), s.end(), s.begin(),
                   [](unsigned char c) { return static_cast<char>(std::toupper(c)); });
    return s;
}

static std::string normalizeFolderName(const std::string &value) {
    std::string normalized;
    for (unsigned char c : value) {
        if (std::isalnum(c)) normalized.push_back(static_cast<char>(std::tolower(c)));
    }
    return normalized;
}

static std::vector<std::string> folderAliases(const std::string &systemId) {
    std::vector<std::string> aliases{systemId, upper(systemId)};
    if (systemId == "gb") aliases.insert(aliases.end(), {"gbc", "GBC", "gameboy", "gameboycolor"});
    if (systemId == "gba") aliases.insert(aliases.end(), {"gameboyadvance", "Game Boy Advance"});
    if (systemId == "nes") aliases.insert(aliases.end(), {"fc", "famicom", "Nintendo Entertainment System"});
    if (systemId == "psp") aliases.insert(aliases.end(), {"playstationportable", "PlayStation Portable"});

    for (const char *configPath : {"/etc/nexus/sd2-folders.conf", "/userdata/system/sd2-folders.conf"}) {
        std::ifstream config(configPath);
        std::string line;
        while (std::getline(config, line)) {
            line = trim(line);
            if (line.empty() || line[0] == '#') continue;
            const auto separator = line.find('|');
            if (separator == std::string::npos) continue;
            if (trim(line.substr(0, separator)) == systemId) {
                const auto alias = trim(line.substr(separator + 1));
                if (!alias.empty()) aliases.push_back(alias);
            }
        }
    }

    std::set<std::string> unique;
    std::vector<std::string> normalized;
    for (const auto &alias : aliases) {
        const auto key = normalizeFolderName(alias);
        if (!key.empty() && unique.insert(key).second) normalized.push_back(key);
    }
    return normalized;
}

static void scanRoms(SystemEntry &system) {
    system.roms.clear();
    if (system.id == "resume" || system.id == "apps" || system.id == "portmaster" || system.id == "settings") return;
    std::error_code ec;
    if (!fs::is_directory("/userdata/system")) return;
    const fs::path userDir = fs::path("/userdata/roms") / system.id;
    fs::create_directories(userDir, ec);

    const auto aliases = folderAliases(system.id);
    std::vector<fs::path> directories{userDir};
    if (system.id != "ports") {
    for (const char *folder : {"Roms", "roms", "ROMS"}) {
        const fs::path root = fs::path("/mnt/nexus-sd2") / folder;
        if (!fs::is_directory(root, ec)) { ec.clear(); continue; }
        for (fs::directory_iterator it(root, ec), end; !ec && it != end; it.increment(ec)) {
            if (!it->is_directory(ec)) continue;
            const auto key = normalizeFolderName(it->path().filename().string());
            if (std::find(aliases.begin(), aliases.end(), key) != aliases.end())
                directories.push_back(it->path());
        }
        ec.clear();
    }
    }

    std::set<std::string> seen;
    for (const auto &dir : directories) {
        if (!fs::is_directory(dir, ec)) { ec.clear(); continue; }
        for (fs::directory_iterator it(dir, ec), end; !ec && it != end; it.increment(ec)) {
            if (it->is_symlink(ec)) { ec.clear(); continue; }
            if (!it->is_regular_file(ec)) continue;
            const std::string ext = lower(it->path().extension().string());
            const std::string key = it->path().lexically_normal().string();
            if (std::find(system.extensions.begin(), system.extensions.end(), ext) != system.extensions.end() &&
                seen.insert(key).second)
                system.roms.push_back(it->path());
        }
        ec.clear();
    }
    std::sort(system.roms.begin(), system.roms.end());
}

static void refreshLibrary(std::vector<SystemEntry> &systems, std::string &message) {
    std::system("/usr/bin/nexus-sd2 scan >/dev/null 2>&1");
    std::size_t total = 0;
    for (auto &system : systems) {
        if (system.id == "apps" || system.id == "portmaster" || system.id == "settings") continue;
        scanRoms(system);
        total += system.roms.size();
    }
    message = "Biblioteka odświeżona. Znaleziono " + std::to_string(total) + " gier.";
}

static TTF_Font *openFont(int size) {
    const char *paths[] = {
        "/usr/share/fonts/dejavu/DejaVuSans.ttf",
        "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf",
        "/usr/share/fonts/dejavu/DejaVuSansCondensed.ttf"
    };
    for (const char *path : paths) {
        if (fs::exists(path)) {
            if (TTF_Font *font = TTF_OpenFont(path, size)) return font;
        }
    }
    return nullptr;
}

static void text(SDL_Renderer *renderer, TTF_Font *font, const std::string &value,
                 int x, int y, SDL_Color color) {
    if (!font || value.empty()) return;
    SDL_Surface *surface = TTF_RenderUTF8_Blended(font, value.c_str(), color);
    if (!surface) return;
    SDL_Texture *texture = SDL_CreateTextureFromSurface(renderer, surface);
    if (texture) {
        SDL_Rect dst{x, y, surface->w, surface->h};
        SDL_RenderCopy(renderer, texture, nullptr, &dst);
        SDL_DestroyTexture(texture);
    }
    SDL_FreeSurface(surface);
}

static void rect(SDL_Renderer *renderer, int x, int y, int w, int h, SDL_Color color) {
    SDL_Rect r{x, y, w, h};
    SDL_SetRenderDrawColor(renderer, color.r, color.g, color.b, color.a);
    SDL_RenderFillRect(renderer, &r);
}

static std::string batteryStatus() {
    const fs::path root("/sys/class/power_supply");
    std::error_code ec;
    if (!fs::is_directory(root, ec)) return "Bateria: --";

    for (fs::directory_iterator it(root, ec), end; !ec && it != end; it.increment(ec)) {
        std::ifstream typeFile(it->path() / "type");
        std::string type;
        if (!std::getline(typeFile, type) || trim(type) != "Battery") continue;

        std::ifstream capacityFile(it->path() / "capacity");
        int capacity = -1;
        if (!(capacityFile >> capacity) || capacity < 0 || capacity > 100)
            return "Bateria: --";

        std::ifstream statusFile(it->path() / "status");
        std::string status;
        std::getline(statusFile, status);
        std::string result = "Bateria: " + std::to_string(capacity) + "%";
        if (trim(status) == "Charging") result += "  Ładowanie";
        return result;
    }
    return "Bateria: --";
}

static std::string readRetroArchSetting(const std::string &key, const std::string &fallback) {
    std::ifstream config("/userdata/system/retroarch/system.cfg");
    std::string line;
    const std::string prefix = key + "=";
    while (std::getline(config, line)) {
        if (line.rfind(prefix, 0) == 0) return trim(line.substr(prefix.size()));
    }
    return fallback;
}

static std::string retroArchModeLabel() {
    const std::string mode = readRetroArchSetting("ra.mode", "0");
    if (mode == "1") return "Ekspert (Expert)";
    if (mode == "2") return "Otwarty (Open)";
    return "Gracz (Player)";
}

static std::string retroArchConfigLabel() {
    return readRetroArchSetting("ra.cfg", "0") == "1"
        ? "Oryginalny (Original)" : "Modyfikowany (Managed)";
}

static void toggleRetroArchSetting(int setting, std::string &message) {
    const std::string command = setting == 0
        ? (readRetroArchSetting("ra.mode", "0") == "0" ? "expert" : "player")
        : (readRetroArchSetting("ra.cfg", "0") == "0" ? "config-original" : "config-modified");
    const std::string invocation = "/usr/bin/nexus-retroarch-mode " + command;
    if (std::system(invocation.c_str()) == 0) {
        message = setting == 0
            ? "Zmieniono tryb RetroArch: " + retroArchModeLabel()
            : "Zmieniono sposób zapisu konfiguracji: " + retroArchConfigLabel();
    } else {
        message = "Nie udało się zmienić ustawień RetroArch.";
    }
}

static void releaseDisplay(SDL_Window *&window, SDL_Renderer *&renderer) {
    if (renderer) SDL_DestroyRenderer(renderer);
    renderer = nullptr;
    if (window) SDL_DestroyWindow(window);
    window = nullptr;
    SDL_QuitSubSystem(SDL_INIT_VIDEO);
}

static bool restoreDisplay(SDL_Window *&window, SDL_Renderer *&renderer, std::string &message) {
    if (SDL_InitSubSystem(SDL_INIT_VIDEO) != 0) {
        message = std::string("Nie można ponownie uruchomić obrazu SDL: ") + SDL_GetError();
        return false;
    }
    SDL_SetHint(SDL_HINT_RENDER_DRIVER, "opengles2");
    SDL_SetHint(SDL_HINT_RENDER_SCALE_QUALITY, "1");
    window = SDL_CreateWindow("NEXUS OS", SDL_WINDOWPOS_UNDEFINED,
        SDL_WINDOWPOS_UNDEFINED, 640, 480, SDL_WINDOW_FULLSCREEN);
    if (!window) {
        message = std::string("Nie można odtworzyć okna NEXUS: ") + SDL_GetError();
        SDL_QuitSubSystem(SDL_INIT_VIDEO);
        return false;
    }
    renderer = SDL_CreateRenderer(window, -1,
        SDL_RENDERER_ACCELERATED | SDL_RENDERER_PRESENTVSYNC);
    if (!renderer) renderer = SDL_CreateRenderer(window, -1, SDL_RENDERER_SOFTWARE);
    if (!renderer) {
        message = std::string("Nie można odtworzyć renderera NEXUS: ") + SDL_GetError();
        SDL_DestroyWindow(window);
        window = nullptr;
        SDL_QuitSubSystem(SDL_INIT_VIDEO);
        return false;
    }
    return true;
}

static bool launchGame(const SystemEntry &system, const fs::path &rom, std::string &message,
                        SDL_Window *&window, SDL_Renderer *&renderer) {
    const bool portScript = system.id == "ports";
    const bool standalonePsp = system.id == "psp";
    const char *executable = standalonePsp ? "/usr/bin/PPSSPPSDL" : "/usr/bin/retroarch";
    if (portScript) {
        std::error_code ec;
        const fs::path portRoot = fs::canonical("/userdata/roms/ports", ec);
        if (ec || fs::is_symlink(rom, ec)) {
            message = "Nieprawidłowy katalog lub plik portu.";
            return true;
        }
        const fs::path script = fs::canonical(rom, ec);
        if (ec || !fs::is_regular_file(script, ec) || script.parent_path() != portRoot ||
            lower(script.extension().string()) != ".sh") {
            message = "Port musi być zwykłym skryptem .sh w /userdata/roms/ports.";
            return true;
        }
    } else {
        if (!fs::exists(executable)) {
            message = standalonePsp ? "Brak emulatora PPSSPP." : "RetroArch nie jest jeszcze zainstalowany.";
            return true;
        }
        if (!standalonePsp && !fs::exists(system.core)) {
            message = "Brak rdzenia emulatora: " + system.core;
            return true;
        }
    }
    fs::create_directories("/userdata/system");
    {
        std::ofstream last("/userdata/system/last-game");
        if (last) last << system.id << "\n" << (portScript ? "portmaster" : system.core) << "\n" << rom.string() << "\n";
    }
    std::system("/usr/bin/nexus-performance game-start >/dev/null 2>&1");
    releaseDisplay(window, renderer);
    pid_t pid = fork();
    if (pid == 0) {
        if (portScript) {
            const std::string scriptName = rom.filename().string();
            setenv("XDG_DATA_HOME", "/userdata/system", 1);
            setenv("HM_TOOLS_DIR", "/userdata/system", 1);
            setenv("HM_PORTS_DIR", "/userdata/roms/ports", 1);
            setenv("HM_SCRIPTS_DIR", "/userdata/roms/ports", 1);
            setenv("SDL_VIDEODRIVER", "kmsdrm", 1);
            setenv("SDL_AUDIODRIVER", "alsa", 1);
            setenv("SDL_RENDER_DRIVER", "opengles2", 1);
            setenv("SDL_GAMECONTROLLERCONFIG_FILE", "/userdata/system/PortMaster/gamecontrollerdb.txt", 1);
            if (chdir("/userdata/roms/ports") != 0) _exit(126);
            execl("/bin/sh", "sh", scriptName.c_str(), static_cast<char *>(nullptr));
        } else if (standalonePsp) {
            execl(executable, "PPSSPPSDL", rom.c_str(), static_cast<char *>(nullptr));
        } else {
            execl(executable, "retroarch", "--config",
                  "/etc/nexus/retroarch.cfg", "-L", system.core.c_str(),
                  rom.c_str(), static_cast<char *>(nullptr));
        }
        _exit(127);
    }
    if (pid < 0) {
        std::system("/usr/bin/nexus-performance game-stop >/dev/null 2>&1");
        message = "Nie można uruchomić emulatora.";
        return restoreDisplay(window, renderer, message);
    }
    int status = 0;
    pid_t waited;
    do {
        waited = waitpid(pid, &status, 0);
    } while (waited < 0 && errno == EINTR);
    std::system("/usr/bin/nexus-performance game-stop >/dev/null 2>&1");
    std::system("/usr/bin/nexus-syncthing scan >/dev/null 2>&1");
    if (waited < 0 || (WIFEXITED(status) && WEXITSTATUS(status) == 127)) {
        message = "Nie udało się uruchomić programu.";
    } else if (WIFEXITED(status) && WEXITSTATUS(status) != 0) {
        message = "Program zakończył działanie z kodem " + std::to_string(WEXITSTATUS(status)) + ".";
    } else if (WIFSIGNALED(status)) {
        message = "Program zakończył działanie po sygnale.";
    } else {
        message = "Powrót do NEXUS OS.";
    }
    return restoreDisplay(window, renderer, message);
}

static bool resumeLastGame(const std::vector<SystemEntry> &systems, std::string &message,
                            SDL_Window *&window, SDL_Renderer *&renderer) {
    std::ifstream last("/userdata/system/last-game");
    std::string id, core, path;
    if (!std::getline(last, id) || !std::getline(last, core) ||
        !std::getline(last, path) || id.empty() || core.empty() || path.empty()) {
        message = "Nie zapisano jeszcze ostatniej gry.";
        return true;
    }
    const auto system = std::find_if(systems.begin(), systems.end(),
        [&](const SystemEntry &item) { return item.id == id; });
    const bool portScript = id == "ports" && core == "portmaster";
    if (system == systems.end() || !fs::is_regular_file(path) ||
        (!portScript && !fs::is_regular_file(core))) {
        message = "Ostatnia gra lub jej rdzeń nie jest już dostępny.";
        return true;
    }
    SystemEntry resume = *system;
    resume.core = core;
    return launchGame(resume, fs::path(path), message, window, renderer);
}

static bool launchAppManager(std::string &message, SDL_Window *&window, SDL_Renderer *&renderer) {
    const char *executable = "/usr/bin/nexus-app-manager-ui";
    if (!fs::exists(executable)) {
        message = "Menedżer aplikacji nie jest zainstalowany.";
        return true;
    }
    releaseDisplay(window, renderer);
    pid_t pid = fork();
    if (pid == 0) {
        execl(executable, "nexus-app-manager-ui", static_cast<char *>(nullptr));
        _exit(127);
    }
    if (pid < 0) {
        message = "Nie można uruchomić menedżera aplikacji.";
        return restoreDisplay(window, renderer, message);
    }
    int status = 0;
    pid_t waited;
    do { waited = waitpid(pid, &status, 0); } while (waited < 0 && errno == EINTR);
    if (waited < 0 || (WIFEXITED(status) && WEXITSTATUS(status) == 127))
        message = "Nie udało się uruchomić menedżera aplikacji.";
    else if (WIFEXITED(status) && WEXITSTATUS(status) != 0)
        message = "Menedżer aplikacji zakończył działanie z kodem " + std::to_string(WEXITSTATUS(status)) + ".";
    else
        message = "Powrót do NEXUS OS.";
    return restoreDisplay(window, renderer, message);
}

static bool launchPortMaster(std::string &message, SDL_Window *&window, SDL_Renderer *&renderer) {
    const char *executable = "/usr/bin/nexus-portmaster";
    if (!fs::exists(executable)) {
        message = "PortMaster nie jest zainstalowany.";
        return true;
    }
    releaseDisplay(window, renderer);
    pid_t pid = fork();
    if (pid == 0) {
        execl(executable, "nexus-portmaster", static_cast<char *>(nullptr));
        _exit(127);
    }
    if (pid < 0) {
        message = "Nie można uruchomić PortMaster.";
        return restoreDisplay(window, renderer, message);
    }
    int status = 0;
    pid_t waited;
    do { waited = waitpid(pid, &status, 0); } while (waited < 0 && errno == EINTR);
    if (waited < 0 || (WIFEXITED(status) && WEXITSTATUS(status) == 127))
        message = "Nie udało się uruchomić PortMaster.";
    else if (WIFEXITED(status) && WEXITSTATUS(status) != 0)
        message = "PortMaster zakończył działanie z kodem " + std::to_string(WEXITSTATUS(status)) + ".";
    else
        message = "Powrót do NEXUS OS.";
    return restoreDisplay(window, renderer, message);
}

int main() {
    if (SDL_Init(SDL_INIT_VIDEO | SDL_INIT_GAMECONTROLLER) != 0) {
        std::cerr << "SDL_Init: " << SDL_GetError() << std::endl;
        return 1;
    }
    if (TTF_Init() != 0) {
        std::cerr << "TTF_Init: " << TTF_GetError() << std::endl;
        SDL_Quit();
        return 1;
    }

    SDL_SetHint(SDL_HINT_RENDER_DRIVER, "opengles2");
    SDL_SetHint(SDL_HINT_RENDER_SCALE_QUALITY, "1");
    SDL_Window *window = SDL_CreateWindow("NEXUS OS", SDL_WINDOWPOS_UNDEFINED,
        SDL_WINDOWPOS_UNDEFINED, 640, 480, SDL_WINDOW_FULLSCREEN);
    if (!window) {
        std::cerr << "SDL_CreateWindow: " << SDL_GetError() << std::endl;
        TTF_Quit();
        SDL_Quit();
        return 1;
    }
    SDL_Renderer *renderer = SDL_CreateRenderer(window, -1,
        SDL_RENDERER_ACCELERATED | SDL_RENDERER_PRESENTVSYNC);
    if (!renderer) renderer = SDL_CreateRenderer(window, -1, SDL_RENDERER_SOFTWARE);
    if (!renderer) {
        std::cerr << "SDL_CreateRenderer: " << SDL_GetError() << std::endl;
        SDL_DestroyWindow(window);
        TTF_Quit();
        SDL_Quit();
        return 1;
    }

    TTF_Font *font = openFont(16);
    TTF_Font *small = openFont(12);
    TTF_Font *large = openFont(25);
    std::vector<SystemEntry> systems = loadSystems();
    std::system("/usr/bin/nexus-sd2 scan >/dev/null 2>&1");
    for (auto &system : systems) scanRoms(system);

    SDL_GameController *controller = nullptr;
    for (int i = 0; i < SDL_NumJoysticks(); ++i) {
        if (SDL_IsGameController(i)) {
            controller = SDL_GameControllerOpen(i);
            if (controller) break;
        }
    }

    bool running = true;
    bool inGames = false;
    bool inSettings = false;
    bool powerConfirm = false;
    bool sleepConfirm = false;
    int selectedSystem = 0;
    int selectedGame = 0;
    int selectedSetting = 0;
    std::string message = "Witaj w NEXUS OS. Wybierz system.";
    const int columns = 3;
    std::string battery = batteryStatus();
    Uint32 lastBatteryCheck = SDL_GetTicks();
    bool bootMarked = false;

    while (running) {
        const Uint32 now = SDL_GetTicks();
        if (now - lastBatteryCheck >= 60000) {
            battery = batteryStatus();
            lastBatteryCheck = now;
        }
        SDL_Event event;
        while (SDL_PollEvent(&event)) {
            if (event.type == SDL_QUIT) running = false;
            if (event.type == SDL_KEYDOWN) {
                const SDL_Keycode key = event.key.keysym.sym;
                if (powerConfirm) {
                    if (key == SDLK_y || key == SDLK_RETURN) std::system("poweroff");
                    if (key == SDLK_n || key == SDLK_ESCAPE) powerConfirm = false;
                } else if (sleepConfirm) {
                    if (key == SDLK_y || key == SDLK_RETURN) {
                        sleepConfirm = false;
                        std::system("/usr/bin/nexus-suspend");
                    }
                    if (key == SDLK_n || key == SDLK_ESCAPE) sleepConfirm = false;
                } else if (key == SDLK_s) {
                    sleepConfirm = true;
                } else if (key == SDLK_p) {
                    powerConfirm = true;
                } else if (inSettings) {
                    if (key == SDLK_ESCAPE || key == SDLK_BACKSPACE) inSettings = false;
                    else if (key == SDLK_UP || key == SDLK_DOWN) selectedSetting = 1 - selectedSetting;
                    else if (key == SDLK_LEFT || key == SDLK_RIGHT || key == SDLK_RETURN)
                        toggleRetroArchSetting(selectedSetting, message);
                } else if (inGames) {
                    if (key == SDLK_ESCAPE || key == SDLK_BACKSPACE) inGames = false;
                    else if (key == SDLK_r) {
                        refreshLibrary(systems, message);
                        selectedGame = 0;
                    }
                    else if (key == SDLK_UP && selectedGame > 0) --selectedGame;
                    else if (key == SDLK_DOWN && selectedSystem >= 0 &&
                             selectedGame + 1 < static_cast<int>(systems[selectedSystem].roms.size())) ++selectedGame;
                    else if (key == SDLK_RETURN && selectedSystem >= 0 &&
                             selectedGame < static_cast<int>(systems[selectedSystem].roms.size())) {
                        if (!launchGame(systems[selectedSystem], systems[selectedSystem].roms[selectedGame],
                                        message, window, renderer)) running = false;
                        if (running) scanRoms(systems[selectedSystem]);
                    }
                } else {
                    if (key == SDLK_r) refreshLibrary(systems, message);
                    else if (key == SDLK_LEFT && selectedSystem > 0) --selectedSystem;
                    else if (key == SDLK_RIGHT && selectedSystem + 1 < static_cast<int>(systems.size())) ++selectedSystem;
                    else if (key == SDLK_UP && selectedSystem >= columns) selectedSystem -= columns;
                    else if (key == SDLK_DOWN && selectedSystem + columns < static_cast<int>(systems.size())) selectedSystem += columns;
                    else if (key == SDLK_RETURN && !systems.empty()) {
                        if (systems[selectedSystem].id == "resume") {
                            if (!resumeLastGame(systems, message, window, renderer)) running = false;
                        } else if (systems[selectedSystem].id == "apps") {
                            if (!launchAppManager(message, window, renderer)) running = false;
                        } else if (systems[selectedSystem].id == "portmaster") {
                            if (!launchPortMaster(message, window, renderer)) running = false;
                        } else if (systems[selectedSystem].id == "settings") {
                            inSettings = true;
                            selectedSetting = 0;
                            message = "Wybierz tryb RetroArch.";
                        } else {
                            scanRoms(systems[selectedSystem]);
                            selectedGame = 0;
                            inGames = true;
                        }
                    } else if (key == SDLK_ESCAPE) running = false;
                }
            }
            if (event.type == SDL_CONTROLLERBUTTONDOWN) {
                const auto button = event.cbutton.button;
                if (powerConfirm) {
                    if (button == SDL_CONTROLLER_BUTTON_A) {
                        std::system("sync");
                        if (std::system("poweroff") != 0) message = "Nie udało się wyłączyć konsoli.";
                    }
                    if (button == SDL_CONTROLLER_BUTTON_B) powerConfirm = false;
                } else if (sleepConfirm) {
                    if (button == SDL_CONTROLLER_BUTTON_A) {
                        sleepConfirm = false;
                        std::system("/usr/bin/nexus-suspend");
                    }
                    if (button == SDL_CONTROLLER_BUTTON_B) sleepConfirm = false;
                } else if (button == SDL_CONTROLLER_BUTTON_GUIDE) {
                    sleepConfirm = true;
                } else if (button == SDL_CONTROLLER_BUTTON_START) {
                    powerConfirm = true;
                } else if (inSettings) {
                    if (button == SDL_CONTROLLER_BUTTON_B) inSettings = false;
                    else if (button == SDL_CONTROLLER_BUTTON_DPAD_UP ||
                             button == SDL_CONTROLLER_BUTTON_DPAD_DOWN)
                        selectedSetting = 1 - selectedSetting;
                    else if (button == SDL_CONTROLLER_BUTTON_DPAD_LEFT ||
                             button == SDL_CONTROLLER_BUTTON_DPAD_RIGHT ||
                             button == SDL_CONTROLLER_BUTTON_A)
                        toggleRetroArchSetting(selectedSetting, message);
                } else if (inGames) {
                    auto &roms = systems[selectedSystem].roms;
                    if (button == SDL_CONTROLLER_BUTTON_B) inGames = false;
                    else if (button == SDL_CONTROLLER_BUTTON_X) {
                        refreshLibrary(systems, message);
                        selectedGame = 0;
                    }
                    else if (button == SDL_CONTROLLER_BUTTON_DPAD_UP && selectedGame > 0) --selectedGame;
                    else if (button == SDL_CONTROLLER_BUTTON_DPAD_DOWN && selectedGame + 1 < static_cast<int>(roms.size())) ++selectedGame;
                    else if (button == SDL_CONTROLLER_BUTTON_A && selectedGame < static_cast<int>(roms.size())) {
                        if (!launchGame(systems[selectedSystem], roms[selectedGame],
                                        message, window, renderer)) running = false;
                        if (running) scanRoms(systems[selectedSystem]);
                    }
                } else if (!systems.empty()) {
                    if (button == SDL_CONTROLLER_BUTTON_X) refreshLibrary(systems, message);
                    else if (button == SDL_CONTROLLER_BUTTON_DPAD_LEFT && selectedSystem > 0) --selectedSystem;
                    else if (button == SDL_CONTROLLER_BUTTON_DPAD_RIGHT && selectedSystem + 1 < static_cast<int>(systems.size())) ++selectedSystem;
                    else if (button == SDL_CONTROLLER_BUTTON_DPAD_UP && selectedSystem >= columns) selectedSystem -= columns;
                    else if (button == SDL_CONTROLLER_BUTTON_DPAD_DOWN && selectedSystem + columns < static_cast<int>(systems.size())) selectedSystem += columns;
                    else if (button == SDL_CONTROLLER_BUTTON_A) {
                        if (systems[selectedSystem].id == "resume") {
                            if (!resumeLastGame(systems, message, window, renderer)) running = false;
                        } else if (systems[selectedSystem].id == "apps") {
                            if (!launchAppManager(message, window, renderer)) running = false;
                        } else if (systems[selectedSystem].id == "portmaster") {
                            if (!launchPortMaster(message, window, renderer)) running = false;
                        } else if (systems[selectedSystem].id == "settings") {
                            inSettings = true;
                            selectedSetting = 0;
                            message = "Wybierz tryb RetroArch.";
                        } else {
                            scanRoms(systems[selectedSystem]);
                            selectedGame = 0;
                            inGames = true;
                        }
                    }
                }
            }
        }

        SDL_SetRenderDrawColor(renderer, C_BG.r, C_BG.g, C_BG.b, 255);
        SDL_RenderClear(renderer);
        rect(renderer, 0, 0, 640, 58, C_PANEL);
        rect(renderer, 0, 56, 640, 2, C_ACCENT);
        text(renderer, large, "NEXUS OS", 22, 14, C_TEXT);
        text(renderer, small, "SYSTEM GIER  |  WERSJA ROZWOJOWA", 210, 22, C_MUTED);
        text(renderer, small, battery, 485, 22, C_ACCENT);

        if (powerConfirm) {
            rect(renderer, 90, 150, 460, 160, C_PANEL);
            text(renderer, large, "Wyłączyć konsolę?", 135, 185, C_TEXT);
            text(renderer, font, "A / ENTER — wyłącz", 145, 235, C_ACCENT);
            text(renderer, font, "B / ESC — wróć", 145, 270, C_MUTED);
        } else if (sleepConfirm) {
            rect(renderer, 90, 150, 460, 160, C_PANEL);
            text(renderer, large, "Uśpić konsolę?", 135, 185, C_TEXT);
            text(renderer, font, "A / ENTER — uśpij", 145, 235, C_ACCENT);
            text(renderer, font, "B / ESC — wróć", 145, 270, C_MUTED);
        } else if (inSettings) {
            text(renderer, large, "Ustawienia RetroArch", 24, 82, C_TEXT);
            rect(renderer, 34, 145, 572, 70, selectedSetting == 0 ? C_SELECTED : C_CARD);
            text(renderer, font, "Tryb pracy", 52, 158, C_TEXT);
            text(renderer, font, retroArchModeLabel(), 52, 184, C_ACCENT);
            rect(renderer, 34, 235, 572, 70, selectedSetting == 1 ? C_SELECTED : C_CARD);
            text(renderer, font, "Sposób zapisu konfiguracji", 52, 248, C_TEXT);
            text(renderer, font, retroArchConfigLabel(), 52, 274, C_ACCENT);
            text(renderer, small, "GÓRA / DÓŁ: wybierz   LEWO / PRAWO / A: zmień   B / ESC: wróć", 24, 448, C_MUTED);
        } else if (inGames && selectedSystem < static_cast<int>(systems.size())) {
            auto &system = systems[selectedSystem];
            text(renderer, large, system.name, 24, 82, C_TEXT);
            text(renderer, small, std::to_string(system.roms.size()) + " gier", 24, 116, C_MUTED);
            if (system.roms.empty()) {
                text(renderer, font, "Brak gier w /userdata/roms/" + system.id, 34, 190, C_WARN);
                text(renderer, small, "Skopiuj pliki ROM do tego katalogu i wróć do menu.", 34, 225, C_MUTED);
            } else {
                const int start = std::max(0, selectedGame - 9);
                for (int i = start; i < static_cast<int>(system.roms.size()) && i < start + 12; ++i) {
                    const int y = 150 + (i - start) * 23;
                    if (i == selectedGame) rect(renderer, 24, y - 2, 592, 22, C_SELECTED);
                    text(renderer, font, system.roms[i].filename().string(), 34, y, i == selectedGame ? C_TEXT : C_MUTED);
                }
            }
            text(renderer, small, "A: uruchom   B: wróć", 24, 448, C_MUTED);
        } else {
            text(renderer, large, "Wybierz platformę", 24, 82, C_TEXT);
            if (systems.empty()) {
                text(renderer, font, "Brak konfiguracji systemów.", 24, 150, C_WARN);
            }
            for (int i = 0; i < static_cast<int>(systems.size()); ++i) {
                const int col = i % columns;
                const int row = i / columns;
                const int x = 24 + col * 202;
                const int y = 145 + row * 92;
                rect(renderer, x, y, 184, 76, i == selectedSystem ? C_SELECTED : C_CARD);
                text(renderer, font, systems[i].name, x + 12, y + 12, C_TEXT);
                const std::string subtitle = systems[i].id == "resume"
                    ? "wróć do ostatniej gry"
                    : (systems[i].id == "apps" ? "instaluj programy"
                    : (systems[i].id == "portmaster" ? "porty i gry systemu Linux"
                    : (systems[i].id == "settings" ? "Player / Expert" : std::to_string(systems[i].roms.size()) + " gier")));
                text(renderer, small, subtitle, x + 12, y + 43, C_MUTED);
            }
            text(renderer, small, "A: wybierz   START: zasilanie   GUIDE / S: uśpij   P: wyłącz", 24, 448, C_MUTED);
        }

        if (!message.empty() && !powerConfirm && !sleepConfirm) {
            rect(renderer, 0, 416, 640, 24, C_PANEL);
            text(renderer, small, message, 18, 421, C_WARN);
        }
        SDL_RenderPresent(renderer);
        if (!bootMarked) {
            std::system("/usr/sbin/ppbootctl boot >/dev/null 2>&1");
            std::system("/usr/bin/nexus-panel-swap >/dev/null 2>&1");
            bootMarked = true;
        }
        SDL_Delay(16);
    }

    if (controller) SDL_GameControllerClose(controller);
    if (font) TTF_CloseFont(font);
    if (small) TTF_CloseFont(small);
    if (large) TTF_CloseFont(large);
    SDL_DestroyRenderer(renderer);
    SDL_DestroyWindow(window);
    TTF_Quit();
    SDL_Quit();
    return 0;
}
