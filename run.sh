#!/bin/bash

RED=$'\e[1;31m'
GREEN=$'\e[1;32m'
YELLOW=$'\e[1;33m'
WHITE=$'\e[0m'

get_color() {
    local color=$1
    local default_color=$WHITE

    if [ "$color" ]; then
        default_color=$color
    fi
    echo "$default_color"
}

print_text() {
    local text=$1
    local color=$2
    color=$(get_color "$color")
    echo -e "$color$text$WHITE"
}

print_text_br() {
    print_text "$1" "$2"
    echo ""
}

DEVELOPMENT=1
QUALITY=2
PRODUCTION=3

print_text_br "Ingrese el número del entorno que utilizará:"
print_text " [\"$DEVELOPMENT\"]: Desarrollo"
print_text " [\"$QUALITY\"]: Calidad"
print_text " [\"$PRODUCTION\"]: Producción"
read -r -p '> ' enviroment_mode
print_text ""

if [[ ! $enviroment_mode =~ ^[0-9]+$ ]] || [[ $enviroment_mode -lt 1 || $enviroment_mode -gt 3 ]]; then
    print_text_br "Error: entrada inválida." "$RED"
    exit 1
fi

PATH_TO_CONFIG=""

if [ "$enviroment_mode" -eq "$DEVELOPMENT" ]; then
    PATH_TO_CONFIG="./conf/development/"
elif [ "$enviroment_mode" -eq "$QUALITY" ]; then
    PATH_TO_CONFIG="./conf/quality/"
else
    PATH_TO_CONFIG="./conf/production/"
fi

DOCKERCOMPOSE_FILE="${PATH_TO_CONFIG}docker-compose.yml"
ENV_FILE="${PATH_TO_CONFIG}.env"

if [ ! -f "$ENV_FILE" ]; then
    print_text ""
    print_text "ERROR: El archivo \"$ENV_FILE\" no existe." "$RED"

    if [ -f "${PATH_TO_CONFIG}.env.example" ]; then
        cp "${PATH_TO_CONFIG}.env.example" "$ENV_FILE"
        print_text_br "Se ha creado una copia desde \".env.example\"." "$GREEN"
    fi

    exit 1
fi

if [ ! -f "$DOCKERCOMPOSE_FILE" ]; then
    print_text_br "ERROR: El archivo \"$DOCKERCOMPOSE_FILE\" no existe." "$RED"
    exit 1
fi

set -a
source "$ENV_FILE"
set +a

START=1
STOP=2
PERMISSIONS=3
BACKUP=4
MIN_NUM=1
MAX_NUM=4

print_text "Ingrese el número de la acción que desea realizar:"
print_text " [\"$START\"]: Iniciar el proyecto con Docker"
print_text " [\"$STOP\"]: Detener el proyecto con Docker"
print_text " [\"$PERMISSIONS\"]: Dar permisos al proyecto"
print_text " [\"$BACKUP\"]: Backup de base de datos"
read -r -p '> ' todo
print_text ""

if [[ ! $todo =~ ^[0-9]+$ ]] || [[ $todo -lt $MIN_NUM || $todo -gt $MAX_NUM ]]; then
    print_text_br "Error: opción inválida." "$RED"
    exit 1
fi

if [ "$todo" -eq "$START" ]; then
    print_text_br "Levantando servicios con Docker Compose..." "$GREEN"

    docker compose \
        --env-file "$ENV_FILE" \
        --project-name "$PROJECT_NAME" \
        -f "$DOCKERCOMPOSE_FILE" \
        up -d --build
fi

if [ "$todo" -eq "$STOP" ]; then
    print_text_br "Deteniendo y eliminando contenedores..." "$YELLOW"

    docker compose \
        --env-file "$ENV_FILE" \
        --project-name "$PROJECT_NAME" \
        -f "$DOCKERCOMPOSE_FILE" \
        down --remove-orphans
fi

if [ "$todo" -eq "$PERMISSIONS" ]; then
    chmod +x ./scripts/permisos.sh
    source ./scripts/permisos.sh
fi

if [ "$todo" -eq "$BACKUP" ]; then
    BACKUP_PATH="./${VOLUME_BACKUPS}${MYSQL_DATABASE}.sql"
    mkdir -p "$(dirname "$BACKUP_PATH")"

    print_text "Realizando backup de \"$MYSQL_DATABASE\"..." "$YELLOW"

    docker exec "${CONTAINER_NAME}_db" \
        mysqldump \
        -u root \
        --password="$MYSQL_ROOT_PASSWORD" \
        "$MYSQL_DATABASE" > "$BACKUP_PATH"

    if [ "$?" -eq 0 ]; then
        print_text_br "Backup guardado en: $BACKUP_PATH" "$GREEN"
    else
        rm -f "$BACKUP_PATH"
        print_text_br "Error: no se pudo realizar el backup." "$RED"
        exit 1
    fi
fi
