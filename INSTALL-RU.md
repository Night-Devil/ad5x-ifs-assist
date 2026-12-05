# Установка ad5x-ifs-assist (Flashforge AD5X, Z-Mod)

> ⚠️ **ТЕСТОВАЯ ВЕРСИЯ.** Плагин написан, но на реальном принтере ещё
> НЕ проверялся. Устанавливайте и используйте на свой страх и риск.
> Автор не несёт ответственности за поломку принтера, порчу
> филамента или любой другой ущерб.
>
> English version: [INSTALL.md](INSTALL.md).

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

   > **Важно:** блок нужен ДО команды `ENABLE_PLUGIN`. Без него
   > `ENABLE_PLUGIN` ответит «Плагин ad5x-ifs-assist не найден в файлах
   > moonraker.conf, mod_data/extra_plugins.moonraker.conf,
   > mod_data/user.moonraker.conf» — это не ошибка плагина, а отсутствие
   > записи в конфиге. Блок добавляется один раз и при удалении плагина
   > его можно не убирать (см. раздел «Удаление»).

3. Перезагрузи принтер.
4. В консоли: `ENABLE_PLUGIN name=ad5x-ifs-assist`

5. Если `ENABLE_PLUGIN` не сработал (репозиторий не найден, путь не
   существует и т. п.) — есть два пути:

   **а) Без SSH — кнопка «Восстановить».** Открой во Fluidd раздел
   «Обновления» (update manager): после перезагрузки там появится
   строка `ad5x-ifs-assist`. Нажми рядом с ней **Восстановить** —
   Moonraker сам склонирует репозиторий из `origin` в указанный `path`.
   Когда восстановление закончится, снова выполни
   `ENABLE_PLUGIN name=ad5x-ifs-assist` — он зарегистрирует плагин и
   запустит `install.sh`. Затем перезагрузи принтер.

   **б) По SSH — вручную:**

       chroot /usr/data/.mod/.zmod/
       cd /opt/config/mod_data/plugins/
       git clone https://github.com/Night-Devil/ad5x-ifs-assist.git
       exit

   Потом снова выполни `ENABLE_PLUGIN name=ad5x-ifs-assist` и
   перезагрузи принтер.

6. Проверка: в списке макросов появились `IFS_ASSIST_START` и
   `IFS_ASSIST_STOP`.
7. Загрузи TPU в слот IFS штатным способом, запусти `IFS_ASSIST_START`
   — канал прижмётся, в консоли появится сообщение. Готово.

## Переустановка (без SSH)

Полный цикл «снес — поставил заново» через один веб-интерфейс:

1. В консоли Fluidd: `DISABLE_PLUGIN name=ad5x-ifs-assist`
2. Config Files -> `mod_data/plugins/` -> удали папку
   `ad5x-ifs-assist` (корзина рядом с папкой).
3. Блок `[update_manager ad5x-ifs-assist]` в `user.moonraker.conf`
   **не трогай** — он будет «путёвкой» для новой установки.
4. Перезагрузи принтер.
5. «Обновления» -> напротив `ad5x-ifs-assist` нажми **Восстановить**
   (кнопка появляется именно потому, что блок в конфиге есть, а папки
   плагина нет — Moonraker заново заберёт репозиторий).
6. В консоли: `ENABLE_PLUGIN name=ad5x-ifs-assist`
7. Перезагрузи принтер и проверь макросы `IFS_ASSIST_START` /
   `IFS_ASSIST_STOP`.

## 2. Настройка слайсера (OrcaSlicer)

Для работы ассиста ничего в машинных шаблонах слайсера менять не
нужно. Обязательно только следующее (пункт 4 — рекомендация, не
требование плагина):

1. **Профиль филамента TPU** (слот IFS с TPU):
   - Filament start G-code: `IFS_ASSIST_START`
   - Filament end G-code: `IFS_ASSIST_STOP`
   - температура 220–230 C;
   - скорость печати 20–40 мм/с, макс. объёмная скорость ~4 мм3/с;
   - ретракт: 1–2 мм при 25–30 мм/с (direct drive; больше — слив TPU
     в сопле и хуже работа ассиста).

2. **Отправка на принтер**: галка «Use 3MF instead of G-code»
   (Orca 2.5+ с Z-Mod 1.7.5+), протокол Klipper/Octo — иначе смена
   цветов и работа IFS не заведутся.

3. **Выбор канала**: нужный слот IFS выбирается в Orca как обычный
   филамент. Ассист работает с активным каналом принтера.

4. **G-code смены филамента (Change filament G-code)**. Если твой
   профиль использует модифицированный шаблон смены (Bambufy/Nopoop-подобный),
   в его начале стоит `M204 S9000` — ускорение 9000 мм/с2 на всю
   процедуру смены (смена канала, промывка, отбор в бокс), чтобы она
   не ползла на низких ускорениях профиля TPU. В конце шаблона
   ускорение возвращается обратно:

       {if layer_z <= (initial_layer_print_height + 0.001)}
       M204 S[initial_layer_acceleration]
       {else}
       M204 S[default_acceleration]
       {endif}

   Ассисту эта строка не нужна и на его логику не влияет — она только
   ускоряет саму смену. При адаптации шаблона сохраняй пару
   «выставить в начале — вернуть в конце». Если шаблон вызывает макросы
   `_NOPOOP`, `_GOTO_TRASH`, `_SBROS_TRASH` — они должны существовать
   на принтере (см. раздел «Несовместимости»).

Если печатаешь НЕ через IFS (катушка напрямую в экструдере) — перед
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
| «Основной файл плагина не найден» | В репозитории нет файла `ad5x-ifs-assist.cfg` или он без последнего коммита — сделай git pull / переустанови |
| Макросов нет | Проверь `[include ad5x-ifs-assist.cfg]` в printer.cfg, потом RESTART |
| Конфликт с Bambufy/lessWaste/Nopoop | Плагины смены цвета и ассист несовместимы — выбери одно |

## Удаление

### Без SSH (через Fluidd)

1. В консоли Fluidd: `DISABLE_PLUGIN name=ad5x-ifs-assist`
2. Config Files -> `mod_data/plugins/` -> удали папку
   `ad5x-ifs-assist`.
3. Убери блок `[update_manager ad5x-ifs-assist]` из
   `mod_data/user.moonraker.conf`. Если планируешь ставить плагин
   обратно — блок можно оставить, тогда переустановка сведётся к
   `ENABLE_PLUGIN` (см. «Переустановка»).
4. Перезагрузи принтер.

### По SSH

1. Отключи плагин — в консоли Fluidd:

       DISABLE_PLUGIN name=ad5x-ifs-assist

   или по SSH изнутри Z-Mod:

       chroot /usr/data/.mod/.zmod/ sh -c "export SCRIPT_ARGS='name=ad5x-ifs-assist'; ENABLE_PLUGIN name=ad5x-ifs-assist --disable 2>/dev/null || true"

   Если команда disable внутри chroot недоступна — просто выполни
   `DISABLE_PLUGIN` в консоли Fluidd (это штатный путь) и продолжай
   по SSH с шага 2.

2. Удали папку плагина и следы cfg. Пути продублированы, потому что
   часть каталогов доступна и через Z-Mod chroot, и напрямую из
   `/usr/data`:

       rm -rf /usr/data/config/mod_data/plugins/ad5x-ifs-assist
       rm -f  /usr/data/config/ad5x-ifs-assist.cfg
       rm -rf /usr/data/.mod/.zmod/opt/config/mod_data/plugins/ad5x-ifs-assist
       rm -f  /usr/data/.mod/.zmod/opt/config/ad5x-ifs-assist.cfg

3. Убери include из `printer.cfg` и проверь, что следов не осталось:

       sed -i '/\[include ad5x-ifs-assist\.cfg\]/d' /usr/data/config/printer.cfg
       grep -ri "ifs-assist\|ifs_assist" /usr/data/config --include="*.cfg" --include="*.conf" 2>/dev/null

   Последняя команда должна вернуть пусто (или только твой блок
   `[update_manager ...]`, если оставляешь его для переустановки).

4. Убери блок `[update_manager ad5x-ifs-assist]` из
   `mod_data/user.moonraker.conf` вручную (редактором или во Fluidd),
   если не планируешь переустановку.
5. Перезагрузи принтер:

       reboot

6. Проверка: `IFS_ASSIST_VARS` в консоли Fluidd отвечает
   «Unknown command» — макросы удалены вместе с конфигом плагина.

## Для автора

- У скриптов `install.sh`, `update.sh`, `uninstall.sh` в репозитории
  должен стоять бит исполнения: `git update-index --chmod=+x *.sh`.
- Имя конфига единое во всех скриптах: `ad5x-ifs-assist.cfg`
  (через дефисы). Не переименовывать — Z-Mod и скрипты ищут его по
  точному имени.
