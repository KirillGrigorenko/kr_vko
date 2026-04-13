# Имитационная модель ВКО

Курсовой проект. Имитация работы системы воздушно-космической обороны на Bash + SQLite.

## Вариант

| Элемент | Место | Тип / параметры |
|---------|-------|-----------------|
| РЛС1 | Кишинёв | «Воронеж-ДМ», R=4000 км, сектор 200°, азимут 225° |
| РЛС2 | Казань | «Днепр», R=3500 км, сектор 120°, азимут 270° |
| РЛС3 | x=7000 км, y=5000 км | «Дарьял», R=6000 км, сектор 90°, азимут 45° |
| зрдн1 | Уфа | r=600 км, 20 ракет |
| зрдн2 | Курган | r=400 км, 20 ракет |
| зрдн3 | Омск | r=550 км, 20 ракет |
| СПРО | Донецк | r=1300 км, 10 противоракет |

## Состав проекта

```
GenTargets.sh   — генератор целей (выдан преподавателем, не изменять)
config.sh       — все параметры варианта и настройки системы
common.sh       — общие функции (геометрия, HMAC, логирование, БД)
rls.sh          — скрипт РЛС (запускается с параметром 1/2/3)
spro.sh         — скрипт СПРО
zrdn.sh         — скрипт зрдн (запускается с параметром 1/2/3)
kp.sh           — командный пункт ВКО
start.sh        — запуск всей системы
stop.sh         — остановка всей системы
db_queries.sh   — SQL-запросы для статистики
```

## Требования

- **ОС:** только Linux
- **Интерпретатор:** Bash 4+
- **Пакеты:** sqlite3, bc, openssl, xxd

На Ubuntu/Debian установить одной командой:
```bash
sudo apt update && sudo apt install -y sqlite3 bc openssl xxd
```

## Первый запуск

**1. Клонировать проект**
```bash
git clone https://github.com/ВАШ_НИК/kr_vko.git
cd kr_vko
```

**2. Исправить переносы строк** (если файлы редактировались на Windows)
```bash
find . -type f -name "*.sh" -exec sed -i 's/\r$//' {} +
```

**3. Дать права на запуск**
```bash
chmod +x *.sh
```

**4. Запустить всю систему**
```bash
./start.sh
```

Запустятся в фоне: генератор целей, КП, РЛС1/2/3, СПРО, зрдн1/2/3.

**5. Смотреть журналы** (в отдельном терминале)
```bash
tail -f logs/system_journal.log           # главный журнал
tail -f logs/KP_VKO.log
tail -f logs/RLS1_Voronezh_Chisinau.log
tail -f logs/RLS2_Dnepr_Kazan.log
tail -f logs/RLS3_Daryal_x7y5.log
tail -f logs/SPRO_Donetsk.log
tail -f logs/ZRDN1_Ufa.log
tail -f logs/ZRDN2_Kurgan.log
tail -f logs/ZRDN3_Omsk.log
```

**6. Остановить**
```bash
./stop.sh
```

## Запуск / остановка отдельного элемента

```bash
./start.sh gen / rls1 / rls2 / rls3 / spro / zrdn1 / zrdn2 / zrdn3 / kp
./stop.sh  gen / rls1 / rls2 / rls3 / spro / zrdn1 / zrdn2 / zrdn3 / kp
```

## База данных и статистика

БД создаётся автоматически: `db/vko.db`

```bash
./db_queries.sh   # готовые запросы
```

Примеры вручную:
```bash
# Сколько осталось боеприпасов у зрдн
sqlite3 db/vko.db "SELECT system_name, ammo_left FROM system_status WHERE system_name LIKE 'ZRDN%' ORDER BY id DESC LIMIT 3;"

# Кто сбил больше всего
sqlite3 db/vko.db "SELECT system_name, COUNT(*) as kills FROM shots WHERE result='DESTROYED' GROUP BY system_name ORDER BY kills DESC;"

# Сколько зрдн сбило за час
sqlite3 db/vko.db "SELECT system_name, COUNT(*) FROM shots WHERE result='DESTROYED' AND system_name LIKE 'ZRDN%' AND timestamp >= datetime('now','-1 hour') GROUP BY system_name;"

# Сколько целей летело в сторону СПРО
sqlite3 db/vko.db "SELECT COUNT(*) FROM journal WHERE event_type='SPRO_ALERT';"

# Видимые цели (последние обнаружения)
sqlite3 db/vko.db "SELECT DISTINCT target_id, target_type, target_x, target_y, system_name FROM journal WHERE event_type='DETECT' ORDER BY id DESC LIMIT 20;"

# Попытки НСД
sqlite3 db/vko.db "SELECT * FROM nsd_log ORDER BY id DESC;"
```

## Типы целей и скорости

| Тип | Скорость (м/с) | Кто сбивает |
|-----|---------------|-------------|
| BB_BR — боевой блок БР | 8000–10000 | СПРО |
| KR — крылатая ракета | 250–1000 | зрдн |
| SAM — самолёт | 50–249 | зрдн |

Тип определяется на **2-й засечке** по разнице координат.

## Безопасность

- Сообщения между элементами защищены **HMAC-SHA256**
- Подмена сообщения → запись в `nsd_log`
- Запуск от root запрещён
- Запуск не на Linux запрещён
- Двойной запуск одного элемента запрещён

## Пополнение боекомплекта

Автоматически через 120 сек после исчерпания, либо командой от КП: `REFILL`.

## Структура папок

```
kr_vko/
├── *.sh              — скрипты
├── db/vko.db         — БД SQLite (создаётся автоматически)
├── logs/             — журналы каждого элемента
├── messages/
│   ├── to_kp/        — сообщения → КП
│   ├── from_kp/      — сообщения КП → элементы
│   └── heartbeat/    — проверка работоспособности
├── pids/             — PID-файлы процессов
└── temp/shot_results/— результаты стрельбы
```
