# Renewed Perception 2 (ver. 2.0) for IX-Ray Platform

[Список изменений на русском](./CHANGELOG.md#русский) · [Full changelog in English](./CHANGELOG.md#english)

<img width="2560" height="1440" alt="ss_admin_07-31-25_22-37-50_(Затон)" src="https://github.com/user-attachments/assets/d556adab-f3ca-44c1-9157-6a296020699d" />

## Overview

Renewed Perception 2 (HD HUD) is an interface and survival-feedback overhaul for S.T.A.L.K.E.R.: Call of Pripyat on the __IX-Ray Platform__. It modernizes the original interface while preserving its concept and aesthetic, and adds new PDA sections, inventory tools and screen effects for the character's condition.

All textures have been completely redrawn by hand, without using old assets or artificial intelligence technology.

## Remarks

> [!WARNING]
>
> Supported only on __IX-Ray Platform__!

## Features

### HUD

- Redrawn HUD in the HD style: compass bar and minimap with a switchable navigation mode, widescreen side panels, new fonts and a unified type scale and palette
- Motion icon that changes colour and pulses depending on the situation: enemies nearby, anomaly, safe zone (safe zones are listed in the config)
- Stack panel for boosters, indicators and anomaly fields
- Contextual status widget (optional)
- Fire mode indicator, ammo caliber and ammo type icons
- Dot crosshair mode (optional)
- Redrawn cursor, scroll bars, track bars, main menu options, loading screen, task and save messages

### Inventory

- Redrawn inventory with a 16:9 layout, optional inventory grid and 16 slots with persistent and active slot support
- Two sort modes: by category (all, weapons, ammo, armor, devices, consumables, artefacts, attachments) or by order (general, by type, weight, condition, cost, novelty, importance)
- New item tooltip with sections for characteristics, protection, properties, action and modifications
- SVG icons for item properties, upgrade properties, item condition and boosters
- Marks on item cells: drug type for medicine, caliber and bullet type (regular, AP, expansive, flat) for ammo
- Weight and volume: item volumes, outfit and backpack capacity, overload limit and soft penalties for stamina and aim sway
- "Drop all" button and a custom drop amount window
- Redrawn weapon upgrade screen

### PDA

- Redrawn PDA with new sounds for opening, closing, switching tabs, zooming the map and toggling filters
- Map with legend, filters and personal marks (create, edit, delete) and route reset
- Map marks for known places and important characters (VIP)
- Redrawn global maps of Zaton, Jupiter and Pripyat
- Task list divided into primary and secondary, dialog and event log, contacts list
- Statistics: money earned and spent, wounded helped, headshots, deaths, distance travelled, the most valuable found artefact
- Sleep dialog with hour presets and wake-up time
- Optional 3D PDA mode (`Enable3DPDA`); Gunslinger version with a glass shader on the PDA screen

### Encyclopedia

The "Reference" tab of the PDA contains a catalog of articles that fills in as you play:

- Guide to the Zone: survival, emission, psi, radiation, anomalies, artefacts, detectors, mutants, upgrades, travel
- Achievements
- Places of Zaton, Jupiter and Pripyat: discovered when you approach the location
- Characters and factions: discovered when you meet or see them
- Reference books on weapons, ammo, outfits, helmets, artefacts, medicine, devices, mutants and anomalies with characteristics taken from the game configs

### Character condition

- Screen effects for fatigue, bleeding, radiation, thirst and intoxication, configured in `actor_state_effects` profiles (shader, sound, curve and speed of the effect)
- Wound response: bleeding pulses in sync with the heartbeat, adrenaline burst after a hit, slower movement, sprint cost and aim kick
- Thirst (`EnableThirst`) and sleepiness parameters
- Actor state panel with hints for health, radiation, thirst, intoxication, wounds and burns

### Gunslinger Mod

Separate modules for Gunslinger Mod (`HdHudGunslinger`, `HdHud3DPDAGunslinger`):

- Adapted inventory, weapon upgrade screen, PDA and map marks
- Medicine intoxication: accumulates from drugs, chemicals and energy drinks, lowers stamina, weakens treatment above the threshold; antidote clears it
- Thirst indicator and screen effect
- Burning indicator
- Caliber and bullet type marks for Gunslinger ammo
- 3D PDA with a glass shader

### Settings

Settings are available in the IX-Ray addon options (group "Renewed Perception 2"):

| Group | Option |
| --- | --- |
| General | Contextual status widget |
| Navigation | Navigation mode: compass or minimap |
| Inventory | Inventory sort mode, inventory grid |
| Crosshair | Dot crosshair |

## Structure

| Folder | Purpose |
| --- | --- |
| `HdHudBase` | Common part: fonts, textures, shaders, tooltips, screen effects, wound response |
| `HdHudCoP` | Call of Pripyat: HUD, inventory, PDA, encyclopedia, scripts, options |
| `HdHudCS` | Clear Sky layouts |
| `HdHudGunslinger` | Gunslinger Mod compatibility |
| `HdHud3DPDAGunslinger` | 3D PDA for Gunslinger Mod |
| `HdHudMaps` | Maps for the `ixray-paradox-an4` addon |

## Requirements

Installation:

1. Install original Stalker Call of Pripyat 1.6.02
2. Install current version of IX-Ray (minimum 1.3.1)
3. Extract addon archive into the game folder
4. Start the game and play

Link to the current __IX-Ray__ [release](https://github.com/ixray-team/ixray-1.6-stcop/releases/latest)

## Contributors

- Desert Cliff
- Drombeys

Special thanks to **Mra Ogong** for providing the UI sounds!

## License

**Download HD HUD only from the [official repository](https://github.com/ixray-community/ixray-hd-hud).** The [IX-Ray Resource License 1.1](./LICENSE.txt) permits noncommercial use of covered resources only with IX-Ray. You may modify them locally. Mirrors, reuploads and redistribution of original or modified resources, including in mod packs, require separate written permission from the relevant rights holders.

You may distribute your own IX-Ray project with HD HUD as an external dependency. Link to the official repository or download directly from it during installation. Preserve author notices and include the following credit in your project and on download pages you control.

> HD HUD (Renewed Perception 2) by Desert Cliff, Drombeys and contributors
> https://github.com/ixray-community/ixray-hd-hud

This branch introduced [version 1.1](https://github.com/ixray-community/ixray-hd-hud/blob/d319f9d001f886af8590d14cdec15f693d300756/LICENSE.txt) in commit d319f9d. Earlier grants under [CC BY-NC-SA 4.0](./LICENSE-legacy.txt) remain valid. Third-party materials retain their own terms. See section 1 for the scope of each license.

---

## Обзор

Renewed Perception 2 (HD HUD) — переработка интерфейса и обратной связи состояния персонажа для S.T.A.L.K.E.R.: Call of Pripyat на __IX-Ray Platform__. Аддон осовременивает оригинальный интерфейс, сохраняя его задумку и эстетику, и добавляет новые разделы КПК, инструменты инвентаря и экранные эффекты состояния.

Все текстуры полностью перерисованы вручную, без использования старых ресурсов и технологий искусственного интеллекта.

## Примечание

> [!WARNING]
>
> Поддерживается только на __IX-Ray Platform__!

## Возможности

### HUD

- Перерисованный HUD в стиле HD: компас и миникарта с переключением режима навигации, боковые панели для широких экранов, новые шрифты, единая шкала размеров и палитра
- Иконка движения меняет цвет и пульсирует по ситуации: враги рядом, аномалия, безопасная зона (зоны задаются в конфиге)
- Stack Panel для бустеров, индикаторов и аномальных полей
- Контекстный виджет состояния (опционально)
- Индикатор режима огня, иконки калибра и типа патронов
- Режим перекрестия-точки (опционально)
- Перерисованы курсор, полосы прокрутки, ползунки, настройки главного меню, экран загрузки, сообщения о задачах и сохранении

### Инвентарь

- Перерисованный инвентарь в раскладке 16:9, опциональная сетка и 16 слотов с постоянным и активным слотом
- Два режима сортировки: по категориям (все, оружие, боеприпасы, броня, устройства, расходники, артефакты, обвесы) или по порядку (общий, по типу, весу, состоянию, цене, новизне, важности)
- Новая подсказка предмета с разделами: характеристики, защита, свойства, действие, модификации
- SVG-иконки свойств предметов и улучшений, состояния предмета и бустеров
- Метки на ячейках: тип препарата у медикаментов, калибр и тип пули (обычные, бронебойные, экспансивные, плоские) у боеприпасов

### КПК

- Перерисованный КПК с новыми звуками открытия, закрытия, смены вкладок, масштабирования карты и переключения фильтров
- Карта с легендой, фильтрами и личными метками (создание, правка, удаление), сброс маршрута
- Метки на карте для известных мест и важных персонажей (VIP)
- Перерисованные глобальные карты Затона, Юпитера и Припяти
- Список задач с делением на основные и побочные, журнал диалогов и событий, список контактов
- Статистика: заработанные и потраченные деньги, помощь раненым, хедшоты, смерти, пройденный путь, самый ценный найденный артефакт
- Диалог сна с пресетами по часам и временем пробуждения
- Опциональный режим 3D КПК (`Enable3DPDA`); версия для Gunslinger со стеклянным шейдером на экране КПК

### Справка

Вкладка «Справка» в КПК содержит каталог статей, который пополняется по ходу игры:

- Руководство по Зоне: выживание, выброс, пси-излучение, радиация, аномалии, артефакты, детекторы, мутанты, улучшения, перемещение
- Достижения
- Места Затона, Юпитера и Припяти: открываются при приближении к локации
- Персонажи и группировки: открываются при встрече или когда вы их увидели
- Справочники по оружию, боеприпасам, броне, шлемам, артефактам, медицине, устройствам, мутантам и аномалиям с характеристиками из конфигов игры

### Состояние персонажа

- Экранные эффекты усталости, кровотечения, радиации, жажды и интоксикации, настраиваются профилями `actor_state_effects` (шейдер, звук, кривая и скорость эффекта)
- Реакция на ранение: пульс кровотечения синхронизирован с сердцебиением, выброс адреналина после попадания, замедление движения, цена спринта и сбивание прицела
- Параметры жажды (`EnableThirst`) и сонливости
- Панель состояния с подсказками по здоровью, радиации, жажде, интоксикации, ранениям и ожогам

### Gunslinger Mod

Отдельные модули для Gunslinger Mod (`HdHudGunslinger`, `HdHud3DPDAGunslinger`):

- Адаптированные инвентарь, экран улучшения оружия, КПК и метки на карте
- Медикаментозная интоксикация: накапливается от препаратов, химии и энергетиков, снижает выносливость, выше порога ослабляет лечение; антидот снимает её
- Индикатор и экранный эффект жажды
- Индикатор горения
- Метки калибра и типа пули для патронов Gunslinger
- 3D КПК со стеклянным шейдером

### Настройки

Настройки находятся в опциях аддонов IX-Ray (группа «Renewed Perception 2»):

| Группа | Опция |
| --- | --- |
| Общие | Контекстный виджет состояния |
| Навигация | Режим навигации: компас или миникарта |
| Инвентарь | Режим сортировки, сетка инвентаря |
| Перекрестие | Перекрестие-точка |

## Структура

| Папка | Назначение |
| --- | --- |
| `HdHudBase` | Общая часть: шрифты, текстуры, шейдеры, подсказки, экранные эффекты, реакция на ранение |
| `HdHudCoP` | Зов Припяти: HUD, инвентарь, КПК, справка, скрипты, настройки |
| `HdHudCS` | Раскладки для Чистого Неба |
| `HdHudGunslinger` | Совместимость с Gunslinger Mod |
| `HdHud3DPDAGunslinger` | 3D КПК для Gunslinger Mod |
| `HdHudMaps` | Карты для аддона `ixray-paradox-an4` |

## Рекомендации

Установка:

1. Установить оригинальный Stalker Call of Pripyat 1.6.02
2. Установить актуальную версию IX-Ray (минимальная 1.4)
3. Распакуйте архив аддона в папку с игрой
4. Запустите игру и играйте

Ссылка на текущую версию __IX-Ray__ [релиз](https://github.com/ixray-team/ixray-1.6-stcop/releases/latest)

## Контрибьюторы

- Desert Cliff
- Drombeys

Отдельное спасибо **Mra Ogong** за предоставленные звуки интерфейса!

## Лицензия

**Скачивайте HD HUD только из [официального репозитория](https://github.com/ixray-community/ixray-hd-hud).** [Лицензия IX-Ray Resource License 1.1](./LICENSE.txt) разрешает некоммерческое использование подпадающих под неё ресурсов только на IX-Ray. Вы можете изменять их локально. Для создания зеркал, перезаливов и распространения исходных или изменённых ресурсов, в том числе в составе сборок, требуется отдельное письменное разрешение соответствующих правообладателей.

Вы можете распространять собственный проект на IX-Ray с HD HUD в качестве внешней зависимости. Дайте ссылку на официальный репозиторий или настройте прямую загрузку из него при установке. Сохраните сведения об авторах и разместите следующее указание авторства в проекте и на страницах загрузки, которыми вы управляете.

> HD HUD (Renewed Perception 2) by Desert Cliff, Drombeys and contributors
> https://github.com/ixray-community/ixray-hd-hud

В этой ветке [версия 1.1](https://github.com/ixray-community/ixray-hd-hud/blob/d319f9d001f886af8590d14cdec15f693d300756/LICENSE.txt) появилась в коммите d319f9d. Ранее выданные разрешения по [CC BY-NC-SA 4.0](./LICENSE-legacy.txt) сохраняют силу. Для сторонних материалов действуют их собственные условия. Область применения лицензии описана в разделе 1.

## Благодарности
- Mra Ogonk - за обширную коллекцию звуков! Ты очень помог друг, спасибо!
