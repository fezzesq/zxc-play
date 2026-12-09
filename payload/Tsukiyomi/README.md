# tsukiyomi (Hassle Online)

Telegram: **@CUMBOL_BLACTI**

## Установка
1. Удали старую папку `Tsukiyomi` из `HassleOnline/Binaries/Win64/ue4ss/Mods/`.
2. Распакуй папку `Tsukiyomi` из `Tsukiyomi.zip` в `HassleOnline/Binaries/Win64/ue4ss/Mods/`.
3. Запусти игру (или нажми **Restart All Mods** в окне UE4SS).

## Починка до 1000 HP
- Проверенный оффсет `Vehicle + 0x55C (float32)` для текущего билда `HassleOnline-Win64-Shipping.exe` (`SizeOfImage = 0xB21D000`) вшит в код и восстанавливается автоматически.
- Запусти `Mods/Tsukiyomi/Tools/StartVehHelper.bat` — хелпер тихо уйдёт в фон без окна и сам закроется при выходе из игры.
- Починка авто: хоткей **`R`** или кнопка **`Починить авто (1000 HP)`** во вкладке **Транспорт**.
- Переворот авто: только отдельной кнопкой **`Перевернуть авто`** в меню (без хоткея).
