# Język polski i ustawienia regionalne

## Domyślne ustawienia
- Język systemu: polski.
- Kodowanie: UTF-8.
- Ustawienia regionalne: pl_PL.UTF-8.
- Język komunikatów: pl_PL.
- Format dat, liczb i walut: zgodny z polskimi ustawieniami regionalnymi.
- Polskie znaki: ą, ć, ę, ł, ń, ó, ś, ź, ż.
- Próbka kontrolna: „ĄĆĘŁŃÓŚŹŻ ąćęłńóśźż — Zażółć gęślą jaźń”.

Buildroot generuje polską lokalizację dla zewnętrznego zestawu narzędzi glibc. Profil /etc/profile.d/nexus-locale.sh ustawia język w powłokach użytkownika. Skrypt startowy menu NEXUS przekazuje te same ustawienia do interfejsów graficznych uruchamianych bezpośrednio przez system inicjujący.

## Elementy NEXUS objęte tłumaczeniem
- Menu główne i komunikaty launchera.
- Menedżer aplikacji NEXUS.
- RetroArch z ustawionym polskim interfejsem użytkownika.
- Polecenia i komunikaty narzędzi nexus-apps oraz nexus-ports.
- Narzędzie diagnostyczne nexus-diagnostics.
- Obsługa Wi-Fi i komunikaty startowe usług systemowych.
- Komunikat powitalny i podstawowa dokumentacja użytkownika.

## Czcionki
Interfejsy SDL2 używają czcionki DejaVu Sans. Czcionka zawiera polskie znaki i jest używana przez SDL_ttf do renderowania tekstu UTF-8.

## Programy zewnętrzne
NEXUS ustawia polską lokalizację procesu, ale nie może samodzielnie przetłumaczyć interfejsu programu, który nie zawiera polskich tłumaczeń. PortMaster, RetroArch, PPSSPP i inne emulatory mają własne mechanizmy językowe. Każdy z nich trzeba sprawdzić osobno po zbudowaniu obrazu. Nazwy marek, platform, standardów, poleceń i ścieżek plików pozostają w oryginalnej postaci, gdy wymagają tego zgodność lub rozpoznawalność.

## Test odbiorczy
1. Sprawdzić wynik polecenia `locale` i potwierdzić `pl_PL.UTF-8`.
2. Uruchomić menu i sprawdzić tekst: „Zażółć gęślą jaźń”.
3. Sprawdzić polskie znaki w menedżerze aplikacji.
4. Sprawdzić komunikaty narzędzi Wi-Fi i diagnostyki.
5. Uruchomić każdy program zewnętrzny i sprawdzić, czy oferuje język polski.
6. Zgłosić brakujące tłumaczenia jako osobne zadania; nie deklarować pełnej lokalizacji programu zewnętrznego bez testu jego interfejsu.
