# Architektura NEXUS OS

## Założenia
NEXUS OS ma być niewielkim, modułowym systemem Linux opartym na Buildroot. System podstawowy powinien być oddzielony od opcjonalnych aplikacji i danych użytkownika wszędzie tam, gdzie pozwala na to sposób uruchamiania i aktualizacji.

## Warstwy systemu
1. Łańcuch rozruchowy: program rozruchowy, jądro, plik DTB i proces inicjujący.
2. System podstawowy: środowisko Buildroot, BusyBox, biblioteki i usługi urządzenia.
3. Obsługa sprzętu: ekran, sterowanie, dźwięk, pamięć masowa, łączność bezprzewodowa, bateria i zasilanie.
4. Interfejs użytkownika: menu główne i ustawienia.
5. Gry: RetroArch, samodzielne emulatory i PortMaster, zależnie od zgodności.
6. Usługi opcjonalne: SSH, udostępnianie plików i synchronizacja, domyślnie wyłączone.
7. Konserwacja: aktualizacje, kopie zapasowe, diagnostyka i odzyskiwanie systemu.

## Zasada zgodności
Nie wolno łączyć zestawu jądra, bibliotek i plików DTB z różnych gałęzi rozwojowych bez udokumentowanych dowodów zgodności. Stos oparty na głównym jądrze Linux i Panfrost może wymagać innego łańcucha rozruchowego oraz innych sterowników niż stos producenta.

## Konfiguracja
Opcje zależne od urządzenia należy umieszczać w katalogach configs/ oraz board/anbernic/rg40xx-h/. Własne pakiety Buildroot należy umieszczać w zewnętrznym drzewie pakietów.

## Aktualizacje
Mechanizm aktualizacji musi obejmować sprawdzanie integralności, możliwość cofnięcia zmian lub odzyskania systemu, obsługę utraty zasilania oraz rozdzielenie systemu od danych użytkownika.

## Język systemu
Domyślnym językiem NEXUS OS jest polski (pl_PL.UTF-8). Interfejsy tworzone w projekcie NEXUS muszą obsługiwać polskie znaki. Programy zewnętrzne zachowują własne mechanizmy tłumaczeń i wymagają osobnej weryfikacji.
