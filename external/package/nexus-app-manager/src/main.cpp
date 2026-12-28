#include <SDL.h>
#include <SDL_ttf.h>

#include <algorithm>
#include <cctype>
#include <cstdio>
#include <cstdlib>
#include <sstream>
#include <string>
#include <sys/wait.h>
#include <vector>
#include <atomic>
#include <cstring>
#include <exception>
#include <functional>
#include <mutex>
#include <thread>

struct Package {
    std::string id;
    std::string label;
    std::string description;
    std::string runtime;
};

static const SDL_Color BG{13, 18, 27, 255};
static const SDL_Color PANEL{23, 31, 44, 255};
static const SDL_Color CARD{31, 42, 58, 255};
static const SDL_Color SELECTED{28, 105, 111, 255};
static const SDL_Color ACCENT{64, 218, 194, 255};
static const SDL_Color FG{239, 244, 249, 255};
static const SDL_Color MUTED{151, 166, 184, 255};
static const SDL_Color WARN{255, 190, 90, 255};

static TTF_Font *openFont(int size) {
    const char *paths[] = {
        "/usr/share/fonts/dejavu/DejaVuSans.ttf",
        "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf",
        "/usr/share/fonts/dejavu/DejaVuSansCondensed.ttf"
    };
    for (const char *path : paths) {
        if (TTF_Font *font = TTF_OpenFont(path, size)) return font;
    }
    return nullptr;
}

static void drawText(SDL_Renderer *renderer, TTF_Font *font, const std::string &value,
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

static std::string fitUtf8(TTF_Font *font, const std::string &value, int maxWidth) {
    if (!font || value.empty()) return value;
    std::string result = value;
    int width = 0, height = 0;
    while (!result.empty() && TTF_SizeUTF8(font, result.c_str(), &width, &height) == 0 && width > maxWidth) {
        std::size_t cut = result.size() - 1;
        while (cut > 0 && (static_cast<unsigned char>(result[cut]) & 0xC0) == 0x80) --cut;
        result.resize(cut);
    }
    if (result != value && !result.empty()) {
        const std::string ellipsis = "...";
        while (!result.empty()) {
            const std::string candidate = result + ellipsis;
            if (TTF_SizeUTF8(font, candidate.c_str(), &width, &height) == 0 && width <= maxWidth) return candidate;
            std::size_t cut = result.size() - 1;
            while (cut > 0 && (static_cast<unsigned char>(result[cut]) & 0xC0) == 0x80) --cut;
            result.resize(cut);
        }
        return ellipsis;
    }
    return result;
}

static void fill(SDL_Renderer *renderer, int x, int y, int w, int h, SDL_Color color) {
    SDL_Rect rect{x, y, w, h};
    SDL_SetRenderDrawColor(renderer, color.r, color.g, color.b, color.a);
    SDL_RenderFillRect(renderer, &rect);
}

static std::string runCommand(const std::string &command) {
    std::string output;
    FILE *pipe = popen((command + " 2>&1").c_str(), "r");
    if (!pipe) return "Nie można uruchomić nexus-apps.";
    char buffer[512];
    while (fgets(buffer, sizeof(buffer), pipe)) {
        const std::size_t used = output.size();
        if (used < 256 * 1024) {
            output.append(buffer, std::min<std::size_t>(std::strlen(buffer), 256 * 1024 - used));
        }
    }
    int status = pclose(pipe);
    if (status == -1) {
        output += "\nNie można odczytać statusu zakończenia polecenia.";
    } else if (WIFEXITED(status) && WEXITSTATUS(status) != 0) {
        output += "\nPolecenie zakończyło się kodem " + std::to_string(WEXITSTATUS(status)) + ".";
    } else if (WIFSIGNALED(status)) {
        output += "\nPolecenie przerwane sygnałem " + std::to_string(WTERMSIG(status)) + ".";
    }
    return output;
}

static bool restoreVideo(SDL_Window *&window, SDL_Renderer *&renderer) {
    if (SDL_InitSubSystem(SDL_INIT_VIDEO) != 0) return false;
    window = SDL_CreateWindow("NEXUS — Menedżer aplikacji", SDL_WINDOWPOS_UNDEFINED,
        SDL_WINDOWPOS_UNDEFINED, 640, 480, SDL_WINDOW_FULLSCREEN);
    if (!window) {
        SDL_QuitSubSystem(SDL_INIT_VIDEO);
        return false;
    }
    renderer = SDL_CreateRenderer(window, -1,
        SDL_RENDERER_ACCELERATED | SDL_RENDERER_PRESENTVSYNC);
    if (!renderer) renderer = SDL_CreateRenderer(window, -1, SDL_RENDERER_SOFTWARE);
    if (!renderer) {
        SDL_DestroyWindow(window);
        window = nullptr;
        SDL_QuitSubSystem(SDL_INIT_VIDEO);
        return false;
    }
    return true;
}

static std::string runPortMasterGui(SDL_Window *&window, SDL_Renderer *&renderer) {
    SDL_DestroyRenderer(renderer);
    renderer = nullptr;
    SDL_DestroyWindow(window);
    window = nullptr;
    SDL_QuitSubSystem(SDL_INIT_VIDEO);
    const std::string output = runCommand("nexus-ports gui");
    if (!restoreVideo(window, renderer))
        return "PortMaster zakończył działanie, ale nie można odtworzyć ekranu NEXUS.";
    return output.empty() ? "Powrót do menedżera aplikacji." : output;
}

static bool safeId(const std::string &id) {
    if (id.empty() || id.size() > 64) return false;
    return std::all_of(id.begin(), id.end(), [](unsigned char c) {
        return (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || (c >= '0' && c <= '9') ||
               c == '.' || c == '_' || c == '-';
    });
}

static std::vector<Package> parsePackages(const std::string &output) {
    std::vector<Package> packages;
    std::istringstream input(output);
    std::string line;
    Package *current = nullptr;
    while (std::getline(input, line)) {
        if (line.empty()) continue;
        if (std::isspace(static_cast<unsigned char>(line.front()))) {
            if (current && current->description.empty()) {
                current->description = line.substr(line.find_first_not_of(" \t"));
            }
            continue;
        }
        std::istringstream fields(line);
        std::string id;
        fields >> id;
        if (!safeId(id)) {
            current = nullptr;
            continue;
        }
        std::string rest;
        std::getline(fields, rest);
        Package package;
        package.id = id;
        package.label = rest.empty() ? id : rest;
        packages.push_back(std::move(package));
        current = &packages.back();
    }
    return packages;
}

static std::vector<Package> refreshPortPackages(std::string &message) {
    const std::string listing = runCommand("nexus-ports list");
    std::vector<Package> ports;
    std::istringstream input(listing);
    std::string line;
    while (std::getline(input, line)) {
        std::istringstream fields(line);
        std::string id, title, description, arch, runtime;
        if (!std::getline(fields, id, '\t')) continue;
        if (!std::getline(fields, title, '\t')) continue;
        std::getline(fields, description, '\t');
        std::getline(fields, arch, '\t');
        std::getline(fields, runtime, '\t');
        if (!safeId(id)) continue;
        Package port;
        port.id = id;
        port.label = title + (arch.empty() ? "" : " [" + arch + "]");
        port.description = description;
        port.runtime = runtime;
        if (!runtime.empty()) port.label += " (środowisko: " + runtime + ")";
        ports.push_back(std::move(port));
    }
    if (ports.empty()) {
        message = listing.find("Nie znaleziono HarbourMaster") != std::string::npos ||
                  listing.find("Nie znaleziono") != std::string::npos
            ? "Zainstaluj PortMaster. Szczegóły: nexus-ports status."
            : "Brak portów lub nie można odczytać katalogu.";
    } else {
        message = "PortMaster: liczba dostępnych portów: " + std::to_string(ports.size());
    }
    return ports;
}

static std::vector<Package> refreshPackages(std::string &message) {
    const std::string refresh = runCommand("nexus-apps repo refresh");
    const std::string listing = runCommand("nexus-apps search");
    auto packages = parsePackages(listing);
    if (packages.empty()) {
        message = listing.find("Nie znaleziono pakietów") != std::string::npos
            ? "Brak dostępnych pakietów w aktywnych indeksach."
            : "Nie udało się pobrać katalogu. Sprawdź sieć i repozytoria.";
    } else {
        message = "Katalog odświeżony. Pakietów: " + std::to_string(packages.size());
    }
    if (refresh.find("Polecenie zakończyło się kodem") != std::string::npos)
        message += " (część repozytoriów jest niedostępna; pozostałe zostały sprawdzone)";
    return packages;
}

static std::thread taskThread;
static std::mutex taskMutex;
static std::atomic<bool> busy{false};
static bool taskReady = false;
static std::vector<Package> taskPackages;
static std::string taskMessage;

static void startTask(std::function<std::vector<Package>(std::string &)> work) {
    if (busy.load()) return;
    if (taskThread.joinable()) taskThread.join();
    {
        std::lock_guard<std::mutex> lock(taskMutex);
        taskReady = false;
    }
    busy.store(true);
    taskThread = std::thread([work = std::move(work)]() mutable {
        std::string resultMessage;
        std::vector<Package> resultPackages;
        try {
            resultPackages = work(resultMessage);
        } catch (const std::exception &error) {
            resultMessage = std::string("Operacja nie powiodła się: ") + error.what();
        } catch (...) {
            resultMessage = "Operacja nie powiodła się z nieznanym błędem.";
        }
        {
            std::lock_guard<std::mutex> lock(taskMutex);
            taskPackages = std::move(resultPackages);
            taskMessage = std::move(resultMessage);
            taskReady = true;
        }
        busy.store(false);
    });
}

static void collectTask(std::vector<Package> &packages, std::string &message, int &selected) {
    if (busy.load()) return;
    if (taskThread.joinable()) taskThread.join();
    std::lock_guard<std::mutex> lock(taskMutex);
    if (!taskReady) return;
    packages = std::move(taskPackages);
    message = std::move(taskMessage);
    taskReady = false;
    selected = 0;
}

int main() {
    if (SDL_Init(SDL_INIT_VIDEO | SDL_INIT_GAMECONTROLLER) != 0) return 1;
    if (TTF_Init() != 0) {
        SDL_Quit();
        return 1;
    }
    SDL_SetHint(SDL_HINT_RENDER_DRIVER, "opengles2");
    SDL_Window *window = SDL_CreateWindow("NEXUS — Menedżer aplikacji", SDL_WINDOWPOS_UNDEFINED,
        SDL_WINDOWPOS_UNDEFINED, 640, 480, SDL_WINDOW_FULLSCREEN);
    if (!window) {
        TTF_Quit();
        SDL_Quit();
        return 1;
    }
    SDL_Renderer *renderer = SDL_CreateRenderer(window, -1,
        SDL_RENDERER_ACCELERATED | SDL_RENDERER_PRESENTVSYNC);
    if (!renderer) renderer = SDL_CreateRenderer(window, -1, SDL_RENDERER_SOFTWARE);
    if (!renderer) {
        SDL_DestroyWindow(window);
        TTF_Quit();
        SDL_Quit();
        return 1;
    }

    TTF_Font *font = openFont(16);
    TTF_Font *small = openFont(12);
    TTF_Font *large = openFont(24);
    if (!font || !small || !large) {
        if (font) TTF_CloseFont(font);
        if (small) TTF_CloseFont(small);
        if (large) TTF_CloseFont(large);
        SDL_DestroyRenderer(renderer);
        SDL_DestroyWindow(window);
        TTF_Quit();
        SDL_Quit();
        return 1;
    }
    SDL_GameController *controller = nullptr;
    for (int i = 0; i < SDL_NumJoysticks(); ++i) {
        if (SDL_IsGameController(i)) {
            controller = SDL_GameControllerOpen(i);
            if (controller) break;
        }
    }

    bool portMode = false;
    std::string message = "Pobieranie katalogu aplikacji...";
    std::vector<Package> packages;
    int selected = 0;
    bool running = true;
    startTask([](std::string &result) { return refreshPackages(result); });

    while (running) {
        collectTask(packages, message, selected);
        SDL_Event event;
        while (SDL_PollEvent(&event)) {
            if (event.type == SDL_QUIT) running = false;
            if (busy.load() && event.type != SDL_QUIT) continue;
            if (event.type == SDL_KEYDOWN) {
                const auto key = event.key.keysym.sym;
                if (key == SDLK_ESCAPE || key == SDLK_BACKSPACE) running = false;
                else if (key == SDLK_t) {
                    portMode = !portMode;
                    message = portMode ? "Pobieranie katalogu PortMaster..." : "Pobieranie katalogu NEXUS...";
                    const bool usePorts = portMode;
                    startTask([usePorts](std::string &result) {
                        if (usePorts) return refreshPortPackages(result);
                        return refreshPackages(result);
                    });
                }
                else if (key == SDLK_p) {
                    message = "Uruchamiam oficjalny interfejs PortMaster...";
                    message = runPortMasterGui(window, renderer);
                }
                else if (key == SDLK_UP && selected > 0) --selected;
                else if (key == SDLK_DOWN && selected + 1 < static_cast<int>(packages.size())) ++selected;
                else if (key == SDLK_r) {
                    message = "Odświeżanie katalogów...";
                    const bool usePorts = portMode;
                    startTask([usePorts](std::string &result) {
                        if (usePorts) {
                            runCommand("nexus-ports refresh");
                            return refreshPortPackages(result);
                        }
                        return refreshPackages(result);
                    });
                } else if (key == SDLK_l && portMode && !packages.empty()) {
                    const auto runtime = packages[selected].runtime;
                    if (safeId(runtime)) {
                        message = "Instalowanie środowiska " + runtime + "...";
                        const auto currentPackages = packages;
                        startTask([runtime, currentPackages](std::string &result) {
                            result = runCommand("nexus-ports runtime-install " + runtime);
                            return currentPackages;
                        });
                    } else message = "Ten port nie wymaga osobnego środowiska uruchomieniowego.";
                } else if (key == SDLK_RETURN && !packages.empty()) {
                    const auto id = packages[selected].id;
                    if (safeId(id)) {
                        message = "Instalowanie " + id + "...";
                        const bool usePorts = portMode;
                        const auto currentPackages = packages;
                        startTask([usePorts, id, currentPackages](std::string &result) {
                            result = usePorts
                                ? runCommand("nexus-ports install " + id)
                                : runCommand("nexus-apps install " + id);
                            return currentPackages;
                        });
                    }
                }
            }
            if (event.type == SDL_CONTROLLERBUTTONDOWN) {
                const auto button = event.cbutton.button;
                if (button == SDL_CONTROLLER_BUTTON_B) running = false;
                else if (button == SDL_CONTROLLER_BUTTON_LEFTSHOULDER) {
                    portMode = !portMode;
                    message = portMode ? "Pobieranie katalogu PortMaster..." : "Pobieranie katalogu NEXUS...";
                    const bool usePorts = portMode;
                    startTask([usePorts](std::string &result) {
                        if (usePorts) return refreshPortPackages(result);
                        return refreshPackages(result);
                    });
                }
                else if (button == SDL_CONTROLLER_BUTTON_Y) {
                    message = "Uruchamiam oficjalny interfejs PortMaster...";
                    runCommand("nexus-ports gui");
                    message = "Powrót do menedżera aplikacji.";
                }
                else if (button == SDL_CONTROLLER_BUTTON_START && portMode && !packages.empty()) {
                    const auto runtime = packages[selected].runtime;
                    if (safeId(runtime)) {
                        message = "Instalowanie środowiska " + runtime + "...";
                        const auto currentPackages = packages;
                        startTask([runtime, currentPackages](std::string &result) {
                            result = runCommand("nexus-ports runtime-install " + runtime);
                            return currentPackages;
                        });
                    } else message = "Ten port nie wymaga osobnego środowiska uruchomieniowego.";
                }
                else if (button == SDL_CONTROLLER_BUTTON_DPAD_UP && selected > 0) --selected;
                else if (button == SDL_CONTROLLER_BUTTON_DPAD_DOWN && selected + 1 < static_cast<int>(packages.size())) ++selected;
                else if (button == SDL_CONTROLLER_BUTTON_X) {
                    message = "Odświeżanie katalogów...";
                    const bool usePorts = portMode;
                    startTask([usePorts](std::string &result) {
                        if (usePorts) {
                            runCommand("nexus-ports refresh");
                            return refreshPortPackages(result);
                        }
                        return refreshPackages(result);
                    });
                } else if (button == SDL_CONTROLLER_BUTTON_A && !packages.empty()) {
                    const auto id = packages[selected].id;
                    if (safeId(id)) {
                        message = "Instalowanie " + id + "...";
                        const bool usePorts = portMode;
                        const auto currentPackages = packages;
                        startTask([usePorts, id, currentPackages](std::string &result) {
                            result = usePorts
                                ? runCommand("nexus-ports install " + id)
                                : runCommand("nexus-apps install " + id);
                            return currentPackages;
                        });
                    }
                }
            }
        }

        SDL_SetRenderDrawColor(renderer, BG.r, BG.g, BG.b, 255);
        SDL_RenderClear(renderer);
        fill(renderer, 0, 0, 640, 58, PANEL);
        fill(renderer, 0, 56, 640, 2, ACCENT);
        drawText(renderer, large, "NEXUS — MENEDŻER APLIKACJI", 20, 15, FG);
        drawText(renderer, small, portMode ? "PORTMASTER — PORTY GIER" : "KATALOG APLIKACJI NEXUS", 350, 24, MUTED);

        if (packages.empty()) {
            fill(renderer, 28, 115, 584, 210, CARD);
            drawText(renderer, font, portMode ? "Brak portów do wyświetlenia." : "Brak dostępnych pakietów.", 50, 155, FG);
            drawText(renderer, small, portMode ? "Sprawdź, czy PortMaster jest zainstalowany." : "Oficjalny indeks jest na razie pusty.", 50, 194, MUTED);
            drawText(renderer, small, portMode ? "Uruchom polecenie nexus-ports status, aby sprawdzić stan usługi." : "Dodaj indeks przez nexus-apps repo add.", 50, 220, MUTED);
            drawText(renderer, small, "P / Y: otwórz PortMaster   X / R: odśwież", 50, 270, ACCENT);
        } else {
            drawText(renderer, small, (portMode ? "Porty: " : "Dostępne pakiety: ") + std::to_string(packages.size()), 24, 76, MUTED);
            const int start = std::max(0, selected - 8);
            for (int i = start; i < static_cast<int>(packages.size()) && i < start + 10; ++i) {
                const int y = 110 + (i - start) * 29;
                if (i == selected) fill(renderer, 22, y - 3, 596, 26, SELECTED);
                drawText(renderer, font, packages[i].id, 34, y, i == selected ? FG : MUTED);
                drawText(renderer, small, packages[i].label, 230, y + 3, i == selected ? FG : MUTED);
            }
        }
        fill(renderer, 0, 416, 640, 24, PANEL);
        drawText(renderer, small, fitUtf8(small, message, 610), 14, 421, WARN);
        drawText(renderer, small, fitUtf8(small, "A: instaluj   START / L: runtime   X / R: odśwież   T / L1: zmień katalog   P / Y: PortMaster GUI   B / ESC: wróć", 610), 18, 448, MUTED);
        SDL_RenderPresent(renderer);
        SDL_Delay(16);
    }

    if (taskThread.joinable()) taskThread.join();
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
