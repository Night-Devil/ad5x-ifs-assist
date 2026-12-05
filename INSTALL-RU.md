# Установка ad5x-ifs-assist (Flashforge AD5X, Z-Mod)

> ⚠️ **ТЕСТОВАЯ ВЕРСИЯ.** Плагин написан, но на реальном принтере ещё
> НЕ проверялся. Устанавливайте и используйте на свой страх и риск.
> Автор не несёт ответственности за поломку принтера, порчу
> филамента или любой другой ущерб.
>
> Английская версия: [INSTALL.md](INSTALL.md).

## 1. Настроить принтер

1. Открой `mod_data/user.moonraker.conf` (Fluidd: настройки -> Config
   Files, или по SSH).
2. Допиши в конец:

       [update_manager ad5x-ifs-assist]
       type: git_repo
       channel: dev
       path: /root/printer_data/config/mod_data/plugins/ad5x-ifs-assist
       origin: https://github.com/Night-Devil/ad5x-ifs-assist.git
       is_system_service: False
       primary_branch: main

3. Перезагрузи принтер.
4. В консоли: `ENABLE_PLUGIN name=ad5x-ifs-assist`

5. Если `ENABLE_PLUGIN` не сработал (репозиторий не найден, путь не
   существует и т. п.) - установи плагин вручную по SSH к принтеру:

       chroot /usr/data/.mod/.zmod/
       cd /opt/config/mod_data/plugins/
       git clone https://github.com/Night-Devil/ad5x-ifs-assist.git
       exit

   Потом снова выполни `ENABLE_PLUGIN name=ad5x-ifs-assist` (он
   зарегистрирует плагин и запустит `install.sh`) и перезагрузи
   принтер.

6. Проверка: в списке макросов появились `IFS_ASSIST_START` и
   `IFS_ASSIST_STOP`.
7. Загрузи TPU в слот IFS штатным способом, запусти `IFS_ASSIST_START`
   - канал прижмётся, в консоли появится сообщение. Готово.

## 2. Настройка слайсера (OrcaSlicer)

Плагин от нарезки не зависит - менять машинный стартовый G-code и
добавлять что-то ещё в слайсер не нужно. Обязательно только следующее:

1. **Профиль филамента TPU** (слот IFS с TPU):
   - Filament start G-code: `IFS_ASSIST_START`
   - Filament end G-code: `IFS_ASSIST_STOP`
   - температура 220-230 C;
   - скорость печати 20-40 мм/с, макс. объёмная скорость ~4 мм3/с;
   - ретракт: 1-2 мм при 25-30 мм/с (direct drive; больше - слив TPU
     в сопле и хуже работа ассиста).

2. **Отправка на принтер**: галка «Use 3MF instead of G-code»
   (Orca 2.5+ с Z-Mod 1.7.5+), протокол Klipper/Octo - иначе смена
   цветов и работа IFS не заведутся.

3. **Выбор канала**: нужный слот IFS выбирается в Orca как обычный
   филамент. Ассист работает с активным каналом принтера.

Если печатаешь НЕ через IFS (катушка напрямую в экструдере) - перед
такой печатью выполни `IFS_ASSIST_STOP`, иначе канал будет прижат.

## 3. Проверка перед первой реальной печатью

1. `IFS_ASSIST_START` в простое -> сообщение в консоли, тик молчит.
2. Короткая одноцветная печать TPU -> толчки только во время печати,
   голова не дёргается.
3. Модель с ретрактами -> никаких ошибок подачи.
4. Убедись, что макросы `IFS_F10`/`F24`/`F39` в твоей версии Z-Mod
   принимают параметры `PRUTOK`, `LEN`, `SPEED`, `WAIT` (список
   макросов и их параметры виден в Fluidd).

## Проблемы

| Симптом | Лечение |
|---|---|
| ENABLE_PLUGIN: не найден репозиторий | Репозиторий должен быть Public, URL без опечаток; либо установи вручную по SSH (раздел 1, шаг 5) |
| «Основной файл плагина не найден» | В репозитории нет файла `ad5x-ifs-assist.cfg` или он без последнего коммита - сделай git pull / переустанови |
| Макросов нет | Проверь `[include ad5x-ifs-assist.cfg]` в printer.cfg, потом RESTART |
| Конфликт с Bambufy/lessWaste/Nopoop | Плагины смены цвета и ассист несовместимы - выбери одно |

## Удаление

`DISABLE_PLUGIN name=ad5x-ifs-assist` -> удалить папку
`mod_data/plugins/ad5x-ifs-assist` (если ставил вручную по SSH) ->
убрать блок из `user.moonraker.conf` -> перезагрузить принтер.
