# Zdalny dostęp do NEXUS OS

## SSH

Obraz kompilacyjny zawiera klienta i serwer OpenSSH. Serwer nie powinien być udostępniany w sieci z pustym hasłem ani bez autoryzowanych kluczy.

Przy pierwszym uruchomieniu skonfiguruj dostęp lokalnie z konsoli:

1. Ustaw hasło administratora poleceniem `passwd`.
2. W komputerze, z którego będziesz się łączyć, wygeneruj klucz: `ssh-keygen -t ed25519`.
3. Skopiuj zawartość klucza publicznego do `/root/.ssh/authorized_keys` na NEXUS OS.
4. Ustaw uprawnienia: `chmod 700 /root/.ssh && chmod 600 /root/.ssh/authorized_keys`.
5. Sprawdź adres urządzenia poleceniem `ip addr`, a następnie połącz się: `ssh root@ADRES_IP`.

Nie przekazuj nikomu klucza prywatnego. Dostęp SSH należy ograniczyć do zaufanej sieci lokalnej.

## Wi-Fi

Po uruchomieniu systemu sprawdź dostępność interfejsu i sterownika:

```sh
ip link
dmesg | grep -Ei 'rtl|rtw|firmware|wlan'
```

Skanowanie sieci:

```sh
nexus-wifi scan
```

Połączenie z siecią:

```sh
nexus-wifi connect "NAZWA_SIECI"
```

Status:

```sh
nexus-wifi status
```

Sterownik i firmware muszą odpowiadać rzeczywistemu modułowi Wi-Fi/Bluetooth zamontowanemu w danej rewizji urządzenia. Obecność pakietów w obrazie nie jest dowodem poprawnego działania sprzętu.

## Dane użytkownika

Przy pierwszym starcie skrypt próbuje rozszerzyć trzecią partycję i system plików ext4 do końca karty SD. Operacja dotyczy wyłącznie partycji userdata utworzonej przez instalator NEXUS OS. Przed aktualizacją obrazu wykonaj kopię katalogu `/userdata`.
