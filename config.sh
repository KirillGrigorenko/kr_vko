#!/bin/bash

BASE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DB_DIR="$BASE_DIR/db"
LOG_DIR="$BASE_DIR/logs"
MSG_DIR="$BASE_DIR/messages"
TEMP_DIR="$BASE_DIR/temp"
PID_DIR="$BASE_DIR/pids"

TARGETS_DIR="/tmp/GenTargets/Targets"
DESTROY_DIR="/tmp/GenTargets/Destroy"

HMAC_KEY="VKO_SECRET_KEY_2024_IU573b"

CHECK_INTERVAL=1
TARGET_STALE_SECONDS=2
SHOT_RESULT_DELAY=2
SHOT_RESULT_CONFIRM_DELAY=3
HEARTBEAT_INTERVAL=30
HEARTBEAT_RESPONSE_TIMEOUT=10
HEARTBEAT_MISSES_BEFORE_OFFLINE=4
MAX_LOG_LINES=5000
AMMO_REFILL_TIME=120

# РЛС1 — Кишинёв, «Воронеж-ДМ»
# Дальность 4000 км, сектор 200°, азимут 225°
# Кишинёв: ~X=2000км, Y=3300км от нач. координат (левый нижний угол карты)
RLS1_NAME="RLS1_Voronezh_Chisinau"
RLS1_TYPE="Voronezh-DM"
RLS1_X=2000000
RLS1_Y=3300000
RLS1_RANGE=4000000
RLS1_ANGLE=225
RLS1_SECTOR=200

# РЛС2 — Казань, «Днепр»
# Дальность 3500 км, сектор 2*60°=120°, азимут 270°
# Казань: ~X=4500км, Y=4000км
RLS2_NAME="RLS2_Dnepr_Kazan"
RLS2_TYPE="Dnepr"
RLS2_X=4500000
RLS2_Y=4000000
RLS2_RANGE=3500000
RLS2_ANGLE=270
RLS2_SECTOR=120

# РЛС3 — координаты заданы явно: x=7000км, y=5000км
# «Дарьял», дальность 6000 км, сектор 90°, азимут 45°
RLS3_NAME="RLS3_Daryal_x7y5"
RLS3_TYPE="Daryal"
RLS3_X=7000000
RLS3_Y=5000000
RLS3_RANGE=6000000
RLS3_ANGLE=45
RLS3_SECTOR=90

# зрдн1 — Уфа, радиус 600 км, 20 ракет
# Уфа: ~X=4500км, Y=3700км
ZRDN1_NAME="ZRDN1_Ufa"
ZRDN1_X=4500000
ZRDN1_Y=3700000
ZRDN1_RANGE=600000
ZRDN1_AMMO=20

# зрдн2 — Курган, радиус 400 км, 20 ракет
# Курган: ~X=5000км, Y=3600км
ZRDN2_NAME="ZRDN2_Kurgan"
ZRDN2_X=5000000
ZRDN2_Y=3600000
ZRDN2_RANGE=400000
ZRDN2_AMMO=20

# зрдн3 — Омск, радиус 550 км, 20 ракет
# Омск: ~X=5400км, Y=3700км
ZRDN3_NAME="ZRDN3_Omsk"
ZRDN3_X=5400000
ZRDN3_Y=3700000
ZRDN3_RANGE=550000
ZRDN3_AMMO=20

# СПРО — Донецк, радиус 1300 км, 10 противоракет
# Донецк: ~X=2500км, Y=3200км
SPRO_NAME="SPRO_Donetsk"
SPRO_X=2500000
SPRO_Y=3200000
SPRO_RANGE=1300000
SPRO_AMMO=10

# Пороги скоростей для определения типа цели (м/с на 2-й засечке = разница координат)
SPEED_BB_MIN=8000
SPEED_BB_MAX=10000
SPEED_KR_MIN=250
SPEED_KR_MAX=1000
SPEED_SAM_MIN=50
SPEED_SAM_MAX=249
